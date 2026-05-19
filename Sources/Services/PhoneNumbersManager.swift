import Foundation
import CallKit
import CoreData

final class PhoneNumbersManager {
    private let contextProvider: ContextProvider

    init(contextProvider: ContextProvider) {
        self.contextProvider = contextProvider
    }

    func updatePhoneNumbers(from note: Note, oldFields: [Field]) {
        let phoneNumberNote = PhoneNumber.Note(id: note.id, title: note.title)
        let numbers: Set<Int64>
        do throws(JournalError) {
            numbers = try Set(phoneNumbers(for: note.fields))
        } catch {
            log(error)
            return
        }
        let deletedNumbers = Set(phoneNumbers(for: oldFields)).subtracting(numbers)
        let backgroundContext = contextProvider.makeNewBackgroundContext()
        backgroundContext.perform {
            do throws(JournalError) {
                if !deletedNumbers.isEmpty {
                    let phoneNumbers = try Self.fetch(numbers: numbers, createMissing: false, in: backgroundContext)
                    for phoneNumber in phoneNumbers {
                        var notes = phoneNumber.notes
                        notes.removeAll(where: { $0.id == phoneNumberNote.id })
                        _ = phoneNumber.updateNotes(notes)
                    }
                }
                if !numbers.isEmpty {
                    let phoneNumbers = try Self.fetch(numbers: numbers, createMissing: true, in: backgroundContext)
                    for phoneNumber in phoneNumbers {
                        var notes = phoneNumber.notes
                        notes.removeAll(where: { $0.id == phoneNumberNote.id })
                        notes.append(phoneNumberNote)
                        _ = phoneNumber.updateNotes(notes)
                    }
                }
                try backgroundContext.journal.save()
            } catch {
                backgroundContext.rollback()
                log(error)
            }
        }
    }

    private func phoneNumbers(for fields: [Field]) -> [Int64] {
        fields.map(\.kind).compactMap { kind in
            if case .customFieldDefinition(let name, let variableValues) = kind, name == "Phone number", let number = variableValues["phone"] {
                return Int64(number.filter(\.isNumber))
            }
            return nil
        }
    }

    private static func fetch(numbers: Set<Int64>, createMissing: Bool, in backgroundContext: NSManagedObjectContext) throws(JournalError) -> [PhoneNumber] {
        let request = PhoneNumber.makeBaseFetchRequest(
            format: "%K IN %@",
            args: #keyPath(PhoneNumber.number), numbers
        )
        var phoneNumbers = try backgroundContext.journal.fetch(request)

        if createMissing {
            let newNumbers = numbers.subtracting(phoneNumbers.map(\.number))
            for number in newNumbers {
                let phoneNumber = PhoneNumber.insert(into: backgroundContext, number: number)
                phoneNumbers.append(phoneNumber)
            }
        }
        return phoneNumbers
    }
}

@MainActor
final class PhoneNumbersCallDirectoryReloader {
    private let viewContext: NSManagedObjectContext
    private var managedObjectContextObjectsDidChangeTask: Task<Void, Never>?
    private var debouncerTask: Task<Void, Never>?
    private static let reloadDebounceDelay: Duration = .milliseconds(500)
    private static let extensionIdentifier = "com.slavabulgakov.fild.CallDirectoryExtension"

    init(contextProvider: ContextProvider) {
        viewContext = contextProvider.viewContext
        let viewContext = self.viewContext
        // ServiceManager retains this service for the app lifetime; use a weak capture to avoid a task/self retain cycle.
        managedObjectContextObjectsDidChangeTask = Task { @MainActor [weak self] in
            for await changes in NotificationCenter.default
                .notifications(named: .NSManagedObjectContextObjectsDidChange, object: viewContext)
                .map(Changes.init) {
                guard let self, self.shouldReload(for: changes) else { continue }
                self.debounce(delay: Self.reloadDebounceDelay) {
                    CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: Self.extensionIdentifier) { error in
                        Task { @MainActor in
                            if let error {
                                log(JournalError.unexpected(originalError: error))
                            }
                        }
                    }
                }
            }
        }
    }

    deinit {
        managedObjectContextObjectsDidChangeTask?.cancel()
        debouncerTask?.cancel()
    }

    private func debounce(delay: Duration, action: @escaping @MainActor () -> Void) {
        debouncerTask?.cancel()
        debouncerTask = Task { @MainActor in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            action()
        }
    }

    private func shouldReload(for changes: Changes) -> Bool {
        changes.inserted.contains(where: isPhoneNumber)
            || changes.updated.contains(where: isPhoneNumber)
            || changes.refreshed.contains(where: isPhoneNumber)
            || changes.deleted.contains(where: isPhoneNumber)
    }

    private func isPhoneNumber(_ object: NSManagedObject) -> Bool {
        object.entity.name == PhoneNumber.entity().name
    }

    private struct Changes {
        let inserted: Set<NSManagedObject>
        let updated: Set<NSManagedObject>
        let refreshed: Set<NSManagedObject>
        let deleted: Set<NSManagedObject>

        init(_ notification: NotificationCenter.Notifications.Element) {
            inserted = notification.userInfo?[NSInsertedObjectsKey] as? Set<NSManagedObject> ?? []
            updated = notification.userInfo?[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
            refreshed = notification.userInfo?[NSRefreshedObjectsKey] as? Set<NSManagedObject> ?? []
            deleted = notification.userInfo?[NSDeletedObjectsKey] as? Set<NSManagedObject> ?? []
        }
    }
}
