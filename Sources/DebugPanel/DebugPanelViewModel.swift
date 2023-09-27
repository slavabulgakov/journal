import SwiftUI

final class DebugPanelViewModel: BaseViewModel {
    @Published var allowCloudKitSync = !UserDefaults.appGroup.bool(forKey: Constants.cloudKitSyncIsOff)
    @Published var shouldClearLocalDB = false
    private let coreData: CoreData
    
    init(_ coreData: CoreData) {
        self.coreData = coreData
    }
    
    func applyAndClose() {
        run {
            UserDefaults.appGroup.set(!allowCloudKitSync, forKey: Constants.cloudKitSyncIsOff)
            if shouldClearLocalDB {
                try coreData.removeOfflineDB()
            }
            exit(0)
        }
    }
}
