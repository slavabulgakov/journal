import SwiftUI
import UIKit

final class MainListViewModel {
    let appVersion: String
    private(set) var items = [MainListItem]()
    private var showCallbacks = [UUID: () -> Void]()
    var title: String = "MainListViewModel"
    private let coordinator: MainListViewCoordinator

    @MainActor
    init(coordinator: MainListViewCoordinator) {
        self.coordinator = coordinator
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

    @MainActor
    func importFromText() {
        coordinator.showShareContentView()
    }
}
