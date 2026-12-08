import Foundation

enum Constants {
    static let appGroupIdentifier = "group.com.slavabulgakov.fild"
    static let dbName = "Journal"
    static let cloudKitContainerIdentifier = "iCloud.com.slavabulgakov.fild.prod.0"
    static let isCloudKitSyncDisabled = "is_cloud_kit_sync_disabled"
    static let isCloudKitSyncDisabledByProcessArgument = processEnvironmentVariable(for: "isCloudKitSyncDisabled") == "1"
    static let isSettingUpDefaultDBDisabled = processEnvironmentVariable(for: "isSettingUpDefaultDBDisabled") == "1"
    static let hideLogPlace = processEnvironmentVariable(for: "hideLogPlace") == "1"
    static let initializeCloudKitSchema = processEnvironmentVariable(for: "initializeCloudKitSchema") == "1"
#if DEBUG
    static let maxFreeNotesCount = 2
    static let removeDeduplicatedRecordsInterval = TimeInterval(60)
#else
    static let maxFreeNotesCount = 200
    static let removeDeduplicatedRecordsInterval = TimeInterval(2 * 30 * 24 * 60 * 60) // 2 months
    static let sentryDSN = Bundle.main.object(forInfoDictionaryKey: "SentryDSN") as? String
#endif
    static let cloudKitLastExportDateKey = "cloud_kit_last_export_date"
    static let cloudKitLastImportDateKey = "cloud_kit_last_import_date"
    static let lastRemoveDeduplicatedRecordsDateKey = "last_remove_deduplicated_records_date"
    static let isShakeToFeedbackEnabled = "is_shake_to_feedback_enabled"
    static let hasCompletedOnboarding = "has_completed_onboarding"
    static let alwaysShowOnboarding = "always_show_onboarding"
    static let lastHandledPhoneNumberTimestampKey = "CallDirectoryHandler.lastHandledPhoneNumberTimestamp"
    static let callDirectoryExtensionIdentifier = "com.slavabulgakov.fild.CallDirectoryExtension"
    static let cloudflareR2 = URL(string: "https://journal.slavabulgakov.workers.dev")!
    static let appScheme = "fild"
    static let appName = "Fild"
    static let premiumSubscriptionName = "Fild Plus"
}

private func processEnvironmentVariable(for key: String) -> String? {
    ProcessInfo.processInfo.environment[key]
}
