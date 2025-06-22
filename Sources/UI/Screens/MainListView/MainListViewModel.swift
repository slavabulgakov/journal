import SwiftUI
import UIKit

final class MainListViewModel {
    let appVersion: String
    private(set) var items = [MainListItem]()
    private var showCallbacks = [UUID: () -> Void]()
    var title: String = "MainListViewModel"

    @MainActor
    init(coordinator: MainListViewCoordinator) {
        appVersion = SystemInfo().appVersion
        add(title: "Folders", show: coordinator.showFoldersList)
        add(title: "Action Links", show: coordinator.showActionLinks)
        add(title: "Trash", show: coordinator.showTrash)
    }

    private func add(title: String, show: @escaping () -> Void) {
        let id = UUID()
        items.append(MainListItem(id: id, title: title))
        showCallbacks[id] = show
    }

    func tap(item: MainListItem) {
        showCallbacks[item.id]?()
    }
}
