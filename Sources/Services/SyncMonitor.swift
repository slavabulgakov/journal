// Idea taken from https://github.com/ggruen/CloudKitSyncMonitor/blob/main/Sources/CloudKitSyncMonitor/SyncMonitor.swift

import CoreData

@MainActor
final class SyncMonitor: ObservableObject {
    @Published var isInProgress = false
    private var monitoringTask: Task<Void, Error>?

    init() {
        monitoringTask = Task {
            await self.listenToSyncEvents()
        }
    }

    deinit {
        monitoringTask?.cancel()
    }

    private func listenToSyncEvents() async {
        let notificationCenter = NotificationCenter.default
        let syncEventStream = notificationCenter.notifications(named: NSPersistentCloudKitContainer.eventChangedNotification)
            .compactMap { notification -> SyncEvent? in
                guard let cloudKitEvent = notification.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey] as? NSPersistentCloudKitContainer.Event else {
                    return nil
                }
                return SyncEvent(from: cloudKitEvent)
            }

        do {
            for await event in syncEventStream {
                try Task.checkCancellation()
                processSyncEvent(event)
            }
        } catch is CancellationError {
        } catch let error as JournalError {
            log(error)
        } catch {
            log(.unexpected(originalError: error))
        }
    }

    private func processSyncEvent(_ event: SyncEvent) {
        if event.startDate != nil, event.endDate == nil {
            isInProgress = true
        } else if event.startDate != nil, event.endDate != nil {
            isInProgress = false
        }
    }

    struct SyncEvent {
        var type: NSPersistentCloudKitContainer.EventType
        var startDate: Date?
        var endDate: Date?
        var succeeded: Bool
        var error: Error?

        init(from cloudKitEvent: NSPersistentCloudKitContainer.Event) {
            self.type = cloudKitEvent.type
            self.startDate = cloudKitEvent.startDate
            self.endDate = cloudKitEvent.endDate
            self.succeeded = cloudKitEvent.succeeded
            self.error = cloudKitEvent.error
        }
    }
}
