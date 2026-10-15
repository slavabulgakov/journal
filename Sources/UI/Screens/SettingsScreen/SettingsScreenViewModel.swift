import CallKit
import SwiftUI
import UniformTypeIdentifiers
import UIKit

final class SettingsScreenViewModel: BaseViewModel {
    let appVersion: String
    @Published var isCallerIDEnabled = false
    private let analytics: AnalyticsManagerProtocol
    var callerIDStatusTitle: String { isCallerIDEnabled ? String(localized: "settings_caller_id_on") : String(localized: "settings_caller_id_off") }

    init(analytics: AnalyticsManagerProtocol) {
        self.analytics = analytics
        appVersion = SystemInfo().appVersion
        super.init()

        NotificationCenter.default.addObserver(self, selector: #selector(refreshCallerIDStatus), name: UIScene.willEnterForegroundNotification, object: nil)
    }

    func trackSeenEvent() {
        analytics.track(ImportTracking.Screen.settings)
    }

    @objc
    func refreshCallerIDStatus() {
        Task {
            await updateCallerIDStatus()
        }
    }

    func updateCallerIDStatus() async {
        isCallerIDEnabled = await CXCallDirectoryManager.sharedInstance.journal.isExtensionEnabled()
    }
}
