import SwiftUI

final class DebugPanelViewModel: BaseViewModel {
    private static let defaults = UserDefaults.appGroup
    @Published var allowCloudKitSync: Bool
    @Published var shouldRemoveCurrentDB = false
    @Published var isLogAlertShown = false
    @Published var isAmplitudeDisabled: Bool {
        didSet {
            AnalyticsModule.isDisabled = isAmplitudeDisabled
        }
    }
    @Published var alwaysShowOnboarding: Bool = defaults.bool(forKey: Constants.alwaysShowOnboarding) {
        didSet {
            Self.defaults.set(alwaysShowOnboarding, forKey: Constants.alwaysShowOnboarding)
        }
    }
    var logAlertMessage = ""
    var isCloudKitSyncDisabledByProcessArgument: Bool
    private let fileManager: JournalFileManager
    private let coordinator: DebugPanelViewCoordinatorProtocol
    
    init(coordinator: DebugPanelViewCoordinatorProtocol, fileManager: JournalFileManager) {
        self.fileManager = fileManager
        self.coordinator = coordinator
        isAmplitudeDisabled = AnalyticsModule.isDisabled
        allowCloudKitSync = !fileManager.isCloudKitSyncDisabled
        isCloudKitSyncDisabledByProcessArgument = Constants.isCloudKitSyncDisabledByProcessArgument
    }
    
    func applyAndClose() {
        run { () throws(JournalError) in
            Self.defaults.set(!allowCloudKitSync, forKey: Constants.isCloudKitSyncDisabled)
            if shouldRemoveCurrentDB {
                try fileManager.removeCurrentDB()
            }
            exit(0)
        }
    }

    #if DEBUG
    func showDebugDuplication() {
        coordinator.showDebugDuplicationView()
    }

    func showDebugPerformanceView() {
        coordinator.showDebugPerformanceView()
    }
    #endif

    func sendTestErrorLog() {
        let message = "Test error log"
        let originalError = NSError(domain: "Debug Panel", code: 12345, userInfo: [NSLocalizedDescriptionKey: "Original error localized description: \(message)"])
        log(
            .unexpected(
                localizedDescription: "Localized description: \(message)",
                reason: "Reason: \(message)",
                originalError: originalError
            )
        )
        logAlertMessage = message
        isLogAlertShown = true
    }

    func sendTestDebugLog() {
        let message = "Test debug log"
        log(.expected(localizedDescription: message))
        logAlertMessage = message
        isLogAlertShown = true
    }

    func close() {
        coordinator.dismiss()
    }

    func makeDBDirectoryURL() -> URL {
        fileManager.makeDBDirectoryURL()
    }
}
