import CallKit
import CoreData

actor LocalPhoneNumbersCallDirectoryReloader {
    private let backgroundContext: NSManagedObjectContext
    private let viewContext: NSManagedObjectContext
    // periphery:ignore
    private var managedObjectContextObjectsDidChangeCancellable: AutoCancel?
    private var managedObjectContextDidSaveTask: Task<Void, Never>?
    private var noteOldFields: [UUID: [Field]] = [:]

    init(contextProvider: ContextProvider) {
        viewContext = contextProvider.viewContext
        backgroundContext = contextProvider.makeNewBackgroundContext()
        Task(priority: .background) {
            await subscribeOnManagedObjectContextObjectsDidChange()
            await subscribeOnManagedObjectContextDidSave()
        }
    }

    deinit {
        managedObjectContextDidSaveTask?.cancel()
    }

    private func subscribeOnManagedObjectContextObjectsDidChange() {
        let nc = NotificationCenter.default
        let token = nc.addObserver(forName: .NSManagedObjectContextObjectsDidChange, object: viewContext, queue: .main) { [weak self] notification in
            guard let self else { return }
            let changes = Changes(notification)
            let notes = changes.allObjects.compactMap({ $0 as? Note })
            for note in notes {
                let oldValues = note.changedValuesForCurrentEvent()
                var oldFields = [Field]()
                do throws(JournalError) {
                    if let data = oldValues[#keyPath(Note.data)] as? Data {
                        oldFields = try JSONDecoder().journal.decode([Field].self, from: data)
                    }
                    let noteID = note.id
                    Task(priority: .background) {
                        await cacheOldFields(oldFields, noteID: noteID)
                    }
                } catch {
                    log(error)
                }
            }
        }
        managedObjectContextObjectsDidChangeCancellable = AutoCancel(onCancel: {
            nc.removeObserver(token)
        })
    }

    private func cacheOldFields(_ oldFields: [Field], noteID: UUID) {
        guard noteOldFields[noteID] == nil else { return }
        noteOldFields[noteID] = oldFields
    }

    private func subscribeOnManagedObjectContextDidSave() {
        let viewContext = viewContext
        managedObjectContextDidSaveTask = Task(priority: .background) { @MainActor [weak self] in
            let notifications = NotificationCenter.default
                .notifications(named: .NSManagedObjectContextDidSave, object: viewContext)
                .map(Changes.init)
            for await changes in notifications {
                guard let self else { return }
                let notes = changes.allObjects.compactMap({ $0 as? Note })
                for note in notes {
                    updatePhoneNumbers(from: note)
                }
            }
        }
    }

    private nonisolated func updatePhoneNumbers(from note: Note) {
        let noteID = note.id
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
                isNoteDeleted: isDeleted,
                noteID: noteID
            )
        }
    }

    private func updatePhoneNumbers(from note: PhoneNumber.Note, newFields: [Field], isNoteDeleted: Bool, noteID: UUID) {
        guard let oldFields = noteOldFields.removeValue(forKey: noteID) else { return }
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

    struct Changes {
        let updated: Set<NSManagedObject>
        let refreshed: Set<NSManagedObject>
        let inserted: Set<NSManagedObject>
        var allObjects: Set<NSManagedObject> {
            updated.union(refreshed).union(inserted)
        }

        init(_ notification: NotificationCenter.Notifications.Element) {
            updated = notification.userInfo?[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
            refreshed = notification.userInfo?[NSRefreshedObjectsKey] as? Set<NSManagedObject> ?? []
            inserted = notification.userInfo?[NSInsertedObjectsKey] as? Set<NSManagedObject> ?? []
        }
    }
}
