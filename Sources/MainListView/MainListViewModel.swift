import SwiftUI
import UIKit

final class MainListViewModel {
    private(set) var items = [MainListItem]()
    private var showCallbacks = [UUID: () -> Void]()
    var title: String = "MainListViewModel"

    @MainActor
    init(coordinator: MainListViewCoordinator) {
        add(title: "Templates", show: coordinator.showTemplatesList)
        add(title: "Folders", show: coordinator.showFoldersList)
        add(title: "Action Links", show: coordinator.showActionLinks)
        add(title: "Schemes", show: coordinator.showSchemesList)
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
