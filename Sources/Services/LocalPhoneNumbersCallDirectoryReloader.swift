import CallKit
import CoreData

actor LocalPhoneNumbersCallDirectoryReloader {
    enum NoteEvent {
        case didChange(NSManagedObjectID, oldData: Data?)
        case didSave(NSManagedObjectID)
    }
    struct NoteDTO {
        var id: UUID
        var title: String
        var data: Data
        var isDeleted: Bool
    }
    private let backgroundContext: NSManagedObjectContext
    private let viewContext: NSManagedObjectContext
    private let notificationCenter = NotificationCenter.default
    private var noteOldFields: [UUID: [Field]] = [:]
    private var managedObjectContextObjectsDidChangeToken: NSObjectProtocol?
    private var managedObjectContextDidSaveToken: NSObjectProtocol?
    private var noteEventsStreamTask: Task<Void, Never>?

    init(contextProvider: ContextProvider) {
        viewContext = contextProvider.viewContext
        backgroundContext = contextProvider.makeNewBackgroundContext()
        Task(priority: .background) {
            await subscribeOnNoteEvents()
        }
    }

    deinit {
        noteEventsStreamTask?.cancel()
    }

    private func subscribeOnNoteEvents() {
        let stream = AsyncStream<NoteEvent>(bufferingPolicy: .unbounded) { continuation in
            managedObjectContextObjectsDidChangeToken = notificationCenter.addObserver(forName: .NSManagedObjectContextObjectsDidChange, object: viewContext, queue: .main) { notification in
                let notes = Self.notes(from: notification)
                for note in notes {
                    let oldValues = note.changedValuesForCurrentEvent()
                    let oldData = oldValues[#keyPath(Note.data)] as? Data
                    continuation.yield(.didChange(note.objectID, oldData: oldData))
                }
            }

            managedObjectContextDidSaveToken = notificationCenter.addObserver(forName: .NSManagedObjectContextDidSave, object: viewContext, queue: .main) { notification in
                let notes = Self.notes(from: notification)
                for note in notes {
                    continuation.yield(.didSave(note.objectID))
                }
            }

            continuation.onTermination = { [weak self] reason in
                guard let self else { return }
                if case .cancelled = reason {
                    Task {
                        await removeObservers()
                    }
                }
            }
        }

        noteEventsStreamTask = Task(priority: .background) {
            for await event in stream {
                do throws(JournalError) {
                    switch event {
                    case .didChange(let noteID, let oldData):
                        let noteID = try fetchNote(by: noteID).id
                        try cacheOldFields(oldData, noteID: noteID)
                    case .didSave(let noteID):
                        let note = try fetchNote(by: noteID)
                        updatePhoneNumbers(from: note)
                    }
                } catch {
                    log(error)
                }
            }
        }
    }

    private nonisolated static func notes(from notification: Notification) -> [Note] {
        let updated = notification.userInfo?[NSUpdatedObjectsKey] as? Set<NSManagedObject> ?? []
        let refreshed = notification.userInfo?[NSRefreshedObjectsKey] as? Set<NSManagedObject> ?? []
        let inserted = notification.userInfo?[NSInsertedObjectsKey] as? Set<NSManagedObject> ?? []
        return updated.union(refreshed).union(inserted).compactMap({ $0 as? Note })
    }

    private func removeObservers() {
        if let managedObjectContextObjectsDidChangeToken {
            notificationCenter.removeObserver(managedObjectContextObjectsDidChangeToken)
        }
        if let managedObjectContextDidSaveToken {
            notificationCenter.removeObserver(managedObjectContextDidSaveToken)
        }
    }

    private func fetchNote(by noteID: NSManagedObjectID) throws(JournalError) -> NoteDTO {
        try backgroundContext.journal.performAndWait { () throws(JournalError) in
            let note = try JournalError.wrap(backgroundContext.existingObject(with: noteID)) as? Note
            let notNilNote = try note.unwrap()
            return NoteDTO(id: notNilNote.id, title: notNilNote.title, data: notNilNote.data, isDeleted: notNilNote.deletedByUser != nil)
        }
    }

    private func cacheOldFields(_ data: Data?, noteID: UUID) throws(JournalError) {
        guard noteOldFields[noteID] == nil else { return }
        var oldFields = [Field]()
        do throws(JournalError) {
            if let data {
                oldFields = try JSONDecoder().journal.decode([Field].self, from: data)
            }
        } catch {
            log(error)
            return
        }
        noteOldFields[noteID] = oldFields
    }

    private func updatePhoneNumbers(from note: NoteDTO) {
        let newFields: [Field]
        do throws(JournalError) {
            newFields = try JSONDecoder().journal.decode([Field].self, from: note.data)
        } catch {
            log(error)
            return
        }
        guard let oldFields = noteOldFields.removeValue(forKey: note.id) else { return }
        let newNumbers = Set(phoneNumbers(for: newFields))
        let oldNumbers = Set(phoneNumbers(for: oldFields))
        let updateNoteNumbers: Set<Int64>
        let deleteNoteNumbers: Set<Int64>
        if note.isDeleted {
            updateNoteNumbers = []
            deleteNoteNumbers = newNumbers.union(oldNumbers)
        } else {
            updateNoteNumbers = newNumbers
            deleteNoteNumbers = oldNumbers.subtracting(newNumbers)
        }
        backgroundContext.performAndWait {
            do throws(JournalError) {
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
                        notes.append(.init(id: note.id, title: note.title))
                        hasPhoneNumbersChanged = phoneNumber.updateNotes(notes) || hasPhoneNumbersChanged
                    }
                }
                try backgroundContext.journal.save()
                if hasPhoneNumbersChanged {
                    Self.reloadExtension()
                }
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
