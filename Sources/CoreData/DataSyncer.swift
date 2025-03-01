import Foundation
import CoreData

final class DataSyncer {
    private let currentActor: CoreData.AppActor
    private let defaults = UserDefaults.appGroup
    private let lastHistoryTokenKey = "DataSyncer.lastHistoryToken"

    @MainActor
    init(_ currentActor: CoreData.AppActor) {
        self.currentActor = currentActor
        Task {
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange).map({ _ in () }) {
                process()
            }
        }
    }

    private func process() {
        do throws(JournalError) {
            let transactions = try fetch()
            sync(transactions)
        } catch {
            log(error)
        }
    }

    private func fetch() throws(JournalError) -> [NSPersistentHistoryTransaction] {
        fatalError()
    }

    private func sync(_ transaction: [NSPersistentHistoryTransaction]) {
        fatalError()
    }

    private func lastCommonTransactionTimestamp(in appActors: [CoreData.AppActor]) -> Date? {
        let sevenDaysAgo = Date().addingTimeInterval(-7 * 24 * 60 * 60)
        let timestamp = appActors.compactMap { lastHistoryTransactionTimestamp(for: $0) }.min() ?? sevenDaysAgo
        return max(timestamp, sevenDaysAgo)
    }

    private func lastHistoryTransactionTimestamp(for appActor: CoreData.AppActor) -> Date? {
        let key = key(for: appActor)
        return defaults.object(forKey: key) as? Date
    }

    private func updateLastHistoryTransactionTimestamp(for appActor: CoreData.AppActor, to newDate: Date?) {
        let key = key(for: appActor)
        defaults.set(newDate, forKey: key)
    }

    private func key(for appActor: CoreData.AppActor) -> String {
        lastHistoryTokenKey + "." + appActor.rawValue
    }
}
