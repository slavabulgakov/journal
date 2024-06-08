import Foundation

enum Constants {
    static let appGroupIdentifier = "group.com.slavabulgakov.Journal"
    static let dbName = "Journal"
    static let cloudKitContainerIdentifier = "iCloud.com.slavabulgakov.Journal1"
    static let isCloudKitSyncDisabled = "is_cloud_kit_sync_disabled"
    static let isCloudKitSyncDisabledByProcessArgument = processArgumentValue(for: "-isCloudKitSyncDisabled") == "1"
    static let isSettingUpDefaultDBDisabled = processArgumentValue(for: "-isSettingUpDefaultDBDisabled") == "1"
#if PRODUCTION
    static let removeDeduplicatedRecordsInterval = TimeInterval(2 * 30 * 24 * 60 * 60) // 2 months
#else
    static let removeDeduplicatedRecordsInterval = TimeInterval(60)
#endif
    static let cloudKitLastExportDateKey = "cloud_kit_last_export_date"
    static let cloudKitLastImportDateKey = "cloud_kit_last_import_date"
    static let lastRemoveDeduplicatedRecordsDateKey = "last_remove_deduplicated_records_date"
    static let deduplicatedFieldName = "deduplicated"
    static let deletedByUserFieldName = "deletedByUser"
}

private func processArgumentValue(for key: String) -> String? {
    let arguments = ProcessInfo.processInfo.arguments
    guard let index = arguments.firstIndex(where: { $0 == key }),
          index + 1 < arguments.count - 1 else { return nil }
    return arguments[index + 1]
}
