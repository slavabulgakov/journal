import SwiftUI

final class DebugPanelViewModel: BaseViewModel {
    @Published var allowCloudKitSync: Bool
    @Published var shouldRemoveCurrentDB = false
    var isCloudKitSyncDisabledByProcessArgument: Bool
    let showDebugDuplication: () -> Void
    private let coreData: CoreData
    private let dismiss: () -> Void
    
    init(_ coreData: CoreData, dismiss: @escaping () -> Void, showDebugDuplication: @escaping () -> Void) {
        self.coreData = coreData
        self.dismiss = dismiss
        self.showDebugDuplication = showDebugDuplication
        allowCloudKitSync = !coreData.isCloudKitSyncDisabled
        isCloudKitSyncDisabledByProcessArgument = Constants.isCloudKitSyncDisabledByProcessArgument
    }
    
    func applyAndClose() {
        run {
            UserDefaults.appGroup.set(!allowCloudKitSync, forKey: Constants.isCloudKitSyncDisabled)
            if shouldRemoveCurrentDB {
                try coreData.removeCurrentDB()
            }
            exit(0)
        }
    }
    
    func cancel() {
        dismiss()
    }
}
