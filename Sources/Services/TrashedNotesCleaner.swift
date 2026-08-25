import UIKit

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
        do {
            try await backgroundContext.journal.perform { () throws(JournalError) in
                let request = Note.makeBaseFetchRequest([
                    NSPredicate(format: "\(#keyPath(Note.deletedByUser)) <= %@", deleteDate as CVarArg),
                    NSPredicate(format: "\(#keyPath(Note.permanentlyDeleted)) == nil"),
                ])
                let notes = try backgroundContext.journal.fetch(request)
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
}
