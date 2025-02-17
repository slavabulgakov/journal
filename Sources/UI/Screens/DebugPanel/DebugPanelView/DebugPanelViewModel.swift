#if DEBUG
import SwiftUI

final class DebugPanelViewModel: BaseViewModel {
    let title = "DebugPanelViewModel"
    @Published var allowCloudKitSync: Bool
    @Published var shouldRemoveCurrentDB = false
    var isCloudKitSyncDisabledByProcessArgument: Bool
    private let coreData: CoreData
    private let coordinator: DebugPanelViewCoordinator
    
    init(_ coreData: CoreData, coordinator: DebugPanelViewCoordinator) {
        self.coreData = coreData
        self.coordinator = coordinator
        allowCloudKitSync = !coreData.isCloudKitSyncDisabled
        isCloudKitSyncDisabledByProcessArgument = Constants.isCloudKitSyncDisabledByProcessArgument
    }
    
    func applyAndClose() {
        run { () throws(JournalError) in
            UserDefaults.appGroup.set(!allowCloudKitSync, forKey: Constants.isCloudKitSyncDisabled)
            if shouldRemoveCurrentDB {
                try coreData.removeCurrentDB()
            }
            exit(0)
        }
    }

    func showDebugDuplication() {
        coordinator.showDebugDuplicationView()
    }

    func showDebugPerfomanceView() {
        coordinator.showDebugPerfomanceView()
    }

    func cancel() {
        coordinator.dismiss()
    }
}
#endif
