import SwiftUI
import UIKit

final class MainListViewModel: ListViewModel {
    @Published var items = [MainListItem]()
    var showCallbacks = [Int: () -> Void]()
    var isAddButtonVisible: Bool { false }
    var title: String = "MainListViewModel"

    func add() {
    }

    func fetch() throws {
    }

    func add(id: Int, title: String, show: @escaping () -> Void) {
        items.append(MainListItem(id: id, title: title))
        showCallbacks[id] = show
    }

    func tap(item: MainListItem) {
        showCallbacks[item.id]?()
    }
}
