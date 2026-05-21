import CallKit
import CoreData

actor PhoneNumbersManager {
    private let contextProvider: ContextProvider
    private let timestampManager: TimestampManager
    private static let callExtensionIdentifier = "com.slavabulgakov.fild.CallDirectoryExtension"
    private var persistentStoreRemoteChangeTask: Task<Void, Never>?
    private var debouncerTask: Task<Void, Never>?
    // periphery:ignore
    private var managedObjectContextObjectsDidChangeCancellable: AutoCancel?

    init(contextProvider: ContextProvider, timestampManager: TimestampManager) {
        self.contextProvider = contextProvider
        self.timestampManager = timestampManager
        Task(priority: .background) {
            await subscribeOnCloudKitNotifications()
            await subscribeOnLocalNotifications()
        }
    }

    deinit {
        persistentStoreRemoteChangeTask?.cancel()
        debouncerTask?.cancel()
    }

    private func subscribeOnCloudKitNotifications() {
        persistentStoreRemoteChangeTask = Task(priority: .background) { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange) {
                guard let self else { continue }
                await self.schedulePersistentHistoryProcessing()
            }
        }
    }

    private func isExtensionEnabled() async -> Bool {
        do {
            let status = try await CXCallDirectoryManager.sharedInstance.enabledStatusForExtension(withIdentifier: Self.callExtensionIdentifier)
            guard case .enabled = status else {
                return false
            }
            return true
        } catch {
            log(JournalError.unexpected(originalError: error))
            return false
        }
    }

    private func schedulePersistentHistoryProcessing() {
        debouncerTask = debounce(task: debouncerTask, delay: .seconds(1)) { [weak self] in
            guard let self else { return }
            guard await isExtensionEnabled() else { return }
            await processPersistentHistory()
        }
    }

    private func processPersistentHistory() async {
        let timestampKey = Constants.lastHandledPhoneNumberTimestampKey
        timestampManager.registerKey(timestampKey)
        let lastTimestamp = timestampManager.lastTimestamp(for: timestampKey) ?? .distantPast
        let backgroundContext = contextProvider.makeNewBackgroundContext()
        do throws(JournalError) {
            try await backgroundContext.journal.perform { () throws(JournalError) in
                let request = PhoneNumber.makeBaseFetchRequest([
                    .init(format: "%K > %@", #keyPath(PhoneNumber.edited), lastTimestamp as CVarArg),
                ])
                let count = try JournalError.wrap(backgroundContext.count(for: request))
                if count > 0 {
                    Self.reloadExtension()
                }
            }
        } catch {
            log(error)
        }
    }

    private nonisolated func updatePhoneNumbers(from note: Note, oldFields: [Field]) {
        let phoneNumberNote = PhoneNumber.Note(id: note.id, title: note.title)
        let isDeleted = note.deletedByUser != nil
        let newFields: [Field]
        do throws(JournalError) {
            newFields = try note.fields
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
            try await backgroundContext.journal.perform { () throws(JournalError) in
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

    private static func reloadExtension() {
        CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: callExtensionIdentifier) { error in
            guard let error else { return }
            let nsError = error as NSError
            if nsError.code == CXErrorCodeCallDirectoryManagerError.extensionDisabled.rawValue {
                return
            }
            log(JournalError.unexpected(originalError: error))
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
                        oldFields = try JournalError.wrap(JSONDecoder().decode([Field].self, from: data))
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
}
