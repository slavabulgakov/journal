#if DEBUG
import SwiftUI

final class DebugPanelViewModel: BaseViewModel {
    let title = "DebugPanelViewModel"
    @Published var allowCloudKitSync: Bool
    @Published var shouldRemoveCurrentDB = false
    var isCloudKitSyncDisabledByProcessArgument: Bool
    private let fileManager: CoreData.FileManager
    private let coordinator: DebugPanelViewCoordinator
    
    init(coordinator: DebugPanelViewCoordinator, fileManager: CoreData.FileManager) {
        self.fileManager = fileManager
        self.coordinator = coordinator
        allowCloudKitSync = !fileManager.isCloudKitSyncDisabled
        isCloudKitSyncDisabledByProcessArgument = Constants.isCloudKitSyncDisabledByProcessArgument
    }
    
    func applyAndClose() {
        run { () throws(JournalError) in
            UserDefaults.appGroup.set(!allowCloudKitSync, forKey: Constants.isCloudKitSyncDisabled)
            if shouldRemoveCurrentDB {
                try fileManager.removeCurrentDB()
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
