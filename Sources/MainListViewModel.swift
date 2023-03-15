import SwiftUI
import UIKit

final class MainListViewModel: ListViewModel {
    @Published var items = [MainListItem]()
    var showCallbacks = [Int: () -> Void]()
    var isAddButtonVisible: Bool { false }
    var title: String = "MainListViewModel"

    func add() {
    }

    func fetch() {
    }

    func add(id: Int, title: String, show: @escaping () -> Void) {
        items.append(MainListItem(id: id, title: title))
        showCallbacks[id] = show
    }

    func tap(item: MainListItem) {
        showCallbacks[item.id]?()
    }
}

final class MainListItem: ObservableObject, ListItem {
    @Published var title: String
    var id: Int

    init(id: Int, title: String) {
        self.id = id
        self.title = title
    }
}
