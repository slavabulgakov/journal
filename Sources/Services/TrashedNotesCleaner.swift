import UIKit
import CoreData

final class TrashedNotesCleaner {
    private let contextProvider: ContextProvider
    private var backgroundTaskID: UIBackgroundTaskIdentifier?
    private var didEnterBackgroundNotificationTask: Task<Void, Never>?

    @MainActor
    init(contextProvider: ContextProvider) {
        self.contextProvider = contextProvider
        didEnterBackgroundNotificationTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didEnterBackgroundNotification).map({ _ in () }) {
                await self?.clean()
            }
        }
    }

    deinit {
        didEnterBackgroundNotificationTask?.cancel()
        didEnterBackgroundNotificationTask = nil
    }

    @MainActor
    private func clean() async {
        let application = UIApplication.shared
        backgroundTaskID = application.beginBackgroundTask(withName: "Remove trashed notes") {
            application.endBackgroundTask(self.backgroundTaskID!)
            self.backgroundTaskID = .invalid
        }

        await Self.deleteExpiredTrashedNotes(contextProvider)

        application.endBackgroundTask(backgroundTaskID!)
        backgroundTaskID = .invalid
    }

    private static func deleteExpiredTrashedNotes(_ contextProvider: ContextProvider) async {
        let interval: TimeInterval = -30 * 24 * 60 * 60
        let deleteDate = Date(timeIntervalSinceNow: interval)
        let backgroundContext = contextProvider.makeNewBackgroundContext()
        do throws(JournalError) {
            try await backgroundContext.journal.perform { () throws(JournalError) in
                let request = Note.makeBaseFetchRequest([
                    NSPredicate(format: "\(#keyPath(Note.movedToTrash)) <= %@", deleteDate as CVarArg),
                    NSPredicate(format: "\(#keyPath(Note.permanentlyDeleted)) == nil"),
                ])
                let notes = try backgroundContext.journal.fetch(request)
                let data = notes.map(\.data)
                Self.deleteAttachments(of: data, backgroundContext: backgroundContext)
                for note in notes {
                    note.delete(in: backgroundContext)
                }
                try backgroundContext.journal.save()
                if notes.count > 0 {
                    log(log: "\(notes.count) trashed notes were removed")
                }
            }
        } catch {
            log(error)
        }
    }

    static func deleteAttachments(of note: Note, contextProvider: ContextProvider) {
        let data = note.data
        Task.detached {
            let backgroundContext = contextProvider.makeNewBackgroundContext()
            backgroundContext.performAndWait {
                deleteAttachments(of: [data], backgroundContext: backgroundContext)
            }
        }
    }

    private static func deleteAttachments(of data: [Data], backgroundContext: NSManagedObjectContext) {
        let fields = data.flatMap {
            do throws(JournalError) {
                return try JSONDecoder().journal.decode([Field].self, from: $0)
            } catch {
                log(error)
                return []
            }
        }
        do throws(JournalError) {
            var ids = [UUID]()
            for field in fields {
                if case .attachment(let attachment) = field.kind, let attachment {
                    ids.append(attachment.id)
                }
            }

            let predicate = NSPredicate(format: "%K IN %@", #keyPath(Attachment.id), ids)
            let request = Attachment.makeBaseFetchRequest([predicate])
            let attachments = try backgroundContext.journal.fetch(request)
            for attachment in attachments {
                attachment.delete(in: backgroundContext)
            }
            try backgroundContext.journal.save()
        } catch {
            log(error)
        }
    }
}
