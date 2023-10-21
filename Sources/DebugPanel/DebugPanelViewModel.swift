import SwiftUI

final class DebugPanelViewModel: BaseViewModel {
    @Published var allowCloudKitSync = !UserDefaults.appGroup.bool(forKey: Constants.disableCloudKitSync)
    @Published var shouldClearLocalDB = false
    private let coreData: CoreData
    private let dismiss: () -> Void
    
    init(_ coreData: CoreData, dismiss: @escaping () -> Void) {
        self.coreData = coreData
        self.dismiss = dismiss
    }
    
    func applyAndClose() {
        run {
            UserDefaults.appGroup.set(!allowCloudKitSync, forKey: Constants.disableCloudKitSync)
            if shouldClearLocalDB {
                try coreData.removeOfflineDB()
            }
            exit(0)
        }
    }
    
    func cancel() {
        dismiss()
    }
}
