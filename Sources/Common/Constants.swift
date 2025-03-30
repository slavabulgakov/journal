import Foundation

enum Constants {
    static let appGroupIdentifier = "group.com.slavabulgakov.Journal"
    static let dbName = "Journal"
    static let cloudKitContainerIdentifier = "iCloud.com.slavabulgakov.Journal1"
    static let isCloudKitSyncDisabled = "is_cloud_kit_sync_disabled"
    static let isCloudKitSyncDisabledByProcessArgument = processEnvironmentVariable(for: "isCloudKitSyncDisabled") == "1"
    static let isSettingUpDefaultDBDisabled = processEnvironmentVariable(for: "isSettingUpDefaultDBDisabled") == "1"
    static let hideLogPlace = processEnvironmentVariable(for: "hideLogPlace") == "1"
#if DEBUG
    static let removeDeduplicatedRecordsInterval = TimeInterval(60)
#else
    static let removeDeduplicatedRecordsInterval = TimeInterval(2 * 30 * 24 * 60 * 60) // 2 months
#endif
    static let cloudKitLastExportDateKey = "cloud_kit_last_export_date"
    static let cloudKitLastImportDateKey = "cloud_kit_last_import_date"
    static let lastRemoveDeduplicatedRecordsDateKey = "last_remove_deduplicated_records_date"
    static let deduplicatedFieldName = "deduplicated"
    static let deletedByUserFieldName = "deletedByUser"
}

private func processEnvironmentVariable(for key: String) -> String? {
    ProcessInfo.processInfo.environment[key]
}
