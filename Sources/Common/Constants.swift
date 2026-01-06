import Foundation

enum Constants {
    static let appGroupIdentifier = "group.com.slavabulgakov.fild"
    static let dbName = "Journal"
    static let cloudKitContainerIdentifier = "iCloud.com.slavabulgakov.fild.test.3"
    static let isCloudKitSyncDisabled = "is_cloud_kit_sync_disabled"
    static let isCloudKitSyncDisabledByProcessArgument = processEnvironmentVariable(for: "isCloudKitSyncDisabled") == "1"
    static let isSettingUpDefaultDBDisabled = processEnvironmentVariable(for: "isSettingUpDefaultDBDisabled") == "1"
    static let hideLogPlace = processEnvironmentVariable(for: "hideLogPlace") == "1"
    static let initializeCloudKitSchema = processEnvironmentVariable(for: "initializeCloudKitSchema") == "1"
#if DEBUG
    static let removeDeduplicatedRecordsInterval = TimeInterval(60)
#else
    static let removeDeduplicatedRecordsInterval = TimeInterval(2 * 30 * 24 * 60 * 60) // 2 months
#endif
    static let cloudKitLastExportDateKey = "cloud_kit_last_export_date"
    static let cloudKitLastImportDateKey = "cloud_kit_last_import_date"
    static let lastRemoveDeduplicatedRecordsDateKey = "last_remove_deduplicated_records_date"
    static let sentryDSN: String = {
        guard let dsn = processEnvironmentVariable(for: "SENTRY_DSN"), !dsn.isEmpty else {
            return ""
        }
        return dsn
    }()
    static var showDebugPanelTapNumberThreshold: Int {
        #if DEBUG
        2
        #else
        20
        #endif
    }
}

private func processEnvironmentVariable(for key: String) -> String? {
    ProcessInfo.processInfo.environment[key]
}
