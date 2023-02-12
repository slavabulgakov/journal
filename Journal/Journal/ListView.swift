import SwiftUI

struct ListView<T: ListViewModel>: View {
    @ObservedObject var viewModel: T

    var body: some View {
        VStack {
            Button("add", action: viewModel.add)
            List(viewModel.items, rowContent: { vm in
                Button(vm.title, action: {
                    viewModel.show(item: vm)
                })
            })
        }.onAppear(perform: viewModel.fetch)
    }
}

protocol ListItem {
    var title: String { get }
}

protocol ListViewModel: ObservableObject {
    associatedtype T: Identifiable, ListItem
    var items: [T] { get }
    func add()
    func fetch()
    func show(item: T)
}
