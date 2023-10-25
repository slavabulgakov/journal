import Foundation

enum Constants {
    static let appGroupIdentifier = "group.com.slavabulgakov.Journal"
    static let dbName = "Journal"
    static let cloudKitContainerIdentifier = "iCloud.com.slavabulgakov.Journal1"
    static let isCloudKitSyncDisabled = "is_cloud_kit_sync_disabled"
    static let isCloudKitSyncDisabledByProcessArgument = processArgumentValue(for: "-isCloudKitSyncDisabled") == "1"
}

private func processArgumentValue(for key: String) -> String? {
    let arguments = ProcessInfo.processInfo.arguments
    guard let index = arguments.firstIndex(where: { $0 == key }),
          index + 1 < arguments.count - 1 else { return nil }
    return arguments[index + 1]
}
