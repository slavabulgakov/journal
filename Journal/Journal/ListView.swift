import SwiftUI

struct ListView<T: ListViewModel>: View {
    @ObservedObject var viewModel: T

    var body: some View {
        VStack {
            if viewModel.isAddButtonVisible {
                Button("add", action: viewModel.add)
            }
            List(viewModel.items, rowContent: { vm in
                Button(vm.title, action: vm.action)
            })
        }.onAppear(perform: viewModel.fetch)
    }
}

protocol ListItem {
    var title: String { get }
    func action()
}

protocol ListViewModel: ObservableObject {
    associatedtype T: Identifiable, ListItem
    var items: [T] { get }
    var isAddButtonVisible: Bool { get }
    func add()
    func fetch()
}
