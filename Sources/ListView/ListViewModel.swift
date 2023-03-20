import SwiftUI

protocol ListItem: Identifiable {
    var title: String { get }
}

protocol ListViewModel: ObservableObject {
    associatedtype T: ListItem
    var items: [T] { get }
    var isAddButtonVisible: Bool { get }
    var title: String { get }
    func add()
    func fetch() throws
    func tap(item: T)
}

final class UnderlyingListViewModel<T: ListViewModel>: ObservableObject {
    var viewModel: T
    @Published var lastErrorMessage = "" {
        didSet { isDisplayingError = true }
    }
    @Published var isDisplayingError = false

    init(_ viewModel: T) {
        self.viewModel = viewModel
    }

    func fetch() {
        do {
            try viewModel.fetch()
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }
}
