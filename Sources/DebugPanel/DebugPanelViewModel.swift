import SwiftUI

final class DebugPanelViewModel: BaseViewModel {
    @Published var allowCloudKitSync: Bool
    @Published var shouldClearLocalDB = false
    var isCloudKitSyncDisabledByProcessArgument: Bool
    private let coreData: CoreData
    private let dismiss: () -> Void
    
    init(_ coreData: CoreData, dismiss: @escaping () -> Void) {
        self.coreData = coreData
        self.dismiss = dismiss
        allowCloudKitSync = !coreData.isCloudKitSyncDisabled
        isCloudKitSyncDisabledByProcessArgument = Constants.isCloudKitSyncDisabledByProcessArgument
    }
    
    func applyAndClose() {
        run {
            UserDefaults.appGroup.set(!allowCloudKitSync, forKey: Constants.isCloudKitSyncDisabled)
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
