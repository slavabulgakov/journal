import CallKit
import CoreData

actor LocalPhoneNumbersCallDirectoryReloader {
    enum NoteEvent {
        case didChange(id: UUID, oldData: Data)
        case didSave(NoteDTO)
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
    private var noteOldData: [UUID: Data] = [:]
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
                    let oldValue = oldValues[#keyPath(Note.data)]
                    assert2(oldValue != nil)
                    guard let oldData = oldValue as? Data else { continue }
                    continuation.yield(.didChange(id: note.id, oldData: oldData))
                }
            }

            managedObjectContextDidSaveToken = notificationCenter.addObserver(forName: .NSManagedObjectContextDidSave, object: viewContext, queue: .main) { notification in
                let notes = Self.notes(from: notification)
                for note in notes {
                    let noteDTO = NoteDTO(id: note.id, title: note.title, data: note.data, isDeleted: note.deletedByUser != nil)
                    continuation.yield(.didSave(noteDTO))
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
                        try cacheOldFields(oldData, noteID: noteID)
                    case .didSave(let note):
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

    private func cacheOldFields(_ data: Data, noteID: UUID) throws(JournalError) {
        guard noteOldData[noteID] == nil else { return }
        noteOldData[noteID] = data
    }

    private func updatePhoneNumbers(from note: NoteDTO) {
        let newFields = decodeFields(from: note.data)
        var oldFields = [Field]()
        if let oldData = noteOldData.removeValue(forKey: note.id) {
            oldFields = decodeFields(from: oldData)
        }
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

    private func decodeFields(from data: Data, path: String = #file, line: Int = #line, function: String = #function) -> [Field] {
        do throws(JournalError) {
            return try JSONDecoder().journal.decode([Field].self, from: data, path: path, line: line, function: function)
        } catch {
            log(error)
            return []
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
