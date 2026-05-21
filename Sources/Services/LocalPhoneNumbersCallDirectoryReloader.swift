import CallKit
import CoreData

actor LocalPhoneNumbersCallDirectoryReloader {
    private let contextProvider: ContextProvider
    // periphery:ignore
    private var managedObjectContextObjectsDidChangeCancellable: AutoCancel?

    init(contextProvider: ContextProvider) {
        self.contextProvider = contextProvider
        Task(priority: .background) {
            await subscribeOnLocalNotifications()
        }
    }

    private func subscribeOnLocalNotifications() {
        let viewContext = contextProvider.viewContext
        let nc = NotificationCenter.default
        let token = nc.addObserver(forName: .NSManagedObjectContextObjectsDidChange, object: viewContext, queue: .main) { [weak self] notification in
            let inserted = notification.userInfo?[NSInsertedObjectsKey] as? Set<NSManagedObject> ?? []
            let updated = notification.userInfo?[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
            for object in inserted.union(updated) {
                guard let note = object as? Note else { continue }
                let oldValues = note.changedValuesForCurrentEvent()
                var oldFields = [Field]()
                do throws(JournalError) {
                    if let data = oldValues[#keyPath(Note.data)] as? Data {
                        oldFields = try JSONDecoder().journal.decode([Field].self, from: data)
                    }
                    self?.updatePhoneNumbers(from: note, oldFields: oldFields)
                } catch {
                    log(error)
                }
            }
        }
        managedObjectContextObjectsDidChangeCancellable = AutoCancel(onCancel: {
            nc.removeObserver(token)
        })
    }

    private nonisolated func updatePhoneNumbers(from note: Note, oldFields: [Field]) {
        let phoneNumberNote = PhoneNumber.Note(id: note.id, title: note.title)
        let isDeleted = note.deletedByUser != nil
        let newFields: [Field]
        do throws(JournalError) {
            newFields = try JSONDecoder().journal.decode([Field].self, from: note.data)
        } catch {
            log(error)
            return
        }
        Task(priority: .background) {
            await self.updatePhoneNumbers(
                from: phoneNumberNote,
                newFields: newFields,
                oldFields: oldFields,
                isNoteDeleted: isDeleted
            )
        }
    }

    private func updatePhoneNumbers(from note: PhoneNumber.Note, newFields: [Field], oldFields: [Field], isNoteDeleted: Bool) async {
        let newNumbers = Set(phoneNumbers(for: newFields))
        let oldNumbers = Set(phoneNumbers(for: oldFields))
        let updateNoteNumbers: Set<Int64>
        let deleteNoteNumbers: Set<Int64>
        if isNoteDeleted {
            updateNoteNumbers = []
            deleteNoteNumbers = newNumbers.union(oldNumbers)
        } else {
            updateNoteNumbers = newNumbers
            deleteNoteNumbers = oldNumbers.subtracting(newNumbers)
        }
        let backgroundContext = contextProvider.makeNewBackgroundContext()
        do throws(JournalError) {
            try backgroundContext.journal.performAndWait { () throws(JournalError) in
                var hasPhoneNumbersChanged = false
                if !deleteNoteNumbers.isEmpty {
                    let phoneNumbers = try Self.fetch(numbers: deleteNoteNumbers, createMissing: false, in: backgroundContext)
                    for phoneNumber in phoneNumbers {
                        var notes = phoneNumber.notes
                        notes.removeAll(where: { $0.id == note.id })
                        hasPhoneNumbersChanged = phoneNumber.updateNotes(notes) || hasPhoneNumbersChanged
                    }
                }
                if !updateNoteNumbers.isEmpty {
                    let phoneNumbers = try Self.fetch(numbers: updateNoteNumbers, createMissing: true, in: backgroundContext)
                    for phoneNumber in phoneNumbers {
                        var notes = phoneNumber.notes
                        notes.removeAll(where: { $0.id == note.id })
                        notes.append(note)
                        hasPhoneNumbersChanged = phoneNumber.updateNotes(notes) || hasPhoneNumbersChanged
                    }
                }
                try backgroundContext.journal.save()
                if hasPhoneNumbersChanged {
                    Self.reloadExtension()
                }
            }
        } catch {
            backgroundContext.rollback()
            log(error)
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

    private static func reloadExtension() {
        CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: Constants.callDirectoryExtensionIdentifier) { error in
            guard let error else { return }
            let nsError = error as NSError
            if nsError.code == CXErrorCodeCallDirectoryManagerError.extensionDisabled.rawValue {
                return
            }
            log(JournalError.unexpected(originalError: error))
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
