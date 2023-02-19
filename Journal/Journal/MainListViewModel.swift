import SwiftUI
import UIKit

final class MainListViewModel: ListViewModel {
    @Published var items = [MainItemViewModel]()
    var isAddButtonVisible: Bool { false }
    var title: String = "MainListViewModel"

    func add() {
    }

    func fetch() {
    }

    func add(title: String, show: @escaping () -> Void) {
        items.append(MainItemViewModel(title: title, show: show))
    }
}

final class MainItemViewModel: ObservableObject, Identifiable, ListItem {
    @Published var title: String
    var show: () -> Void

    init(title: String, show: @escaping () -> Void) {
        self.title = title
        self.show = show
    }

    func tap() {
        show()
    }
}
