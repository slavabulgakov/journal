// Idea taken from https://github.com/ggruen/CloudKitSyncMonitor/blob/main/Sources/CloudKitSyncMonitor/SyncMonitor.swift

import CoreData

@MainActor
final class SyncMonitor: ObservableObject {
    @Published var isInProgress = false
    private var monitoringTask: Task<Void, Error>?

    init() {
        listenToSyncEvents()
    }

    deinit {
        monitoringTask?.cancel()
    }

    private func listenToSyncEvents() {
        let notificationCenter = NotificationCenter.default
        let syncEventStream = notificationCenter.notifications(named: NSPersistentCloudKitContainer.eventChangedNotification)
            .compactMap { notification -> SyncEvent? in
                guard let cloudKitEvent = notification.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey] as? NSPersistentCloudKitContainer.Event else {
                    return nil
                }
                return SyncEvent(from: cloudKitEvent)
            }

        monitoringTask = Task { [weak self] in
            do {
                for await event in syncEventStream {
                    try Task.checkCancellation()
                    self?.processSyncEvent(event)
                }
            } catch is CancellationError {
            } catch let error as JournalError {
                log(error)
            } catch {
                log(.unexpected(originalError: error))
            }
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
        var startDate: Date?
        var endDate: Date?

        init(from cloudKitEvent: NSPersistentCloudKitContainer.Event) {
            self.startDate = cloudKitEvent.startDate
            self.endDate = cloudKitEvent.endDate
        }
    }
}
