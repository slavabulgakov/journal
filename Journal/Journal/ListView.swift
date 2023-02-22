import SwiftUI

struct ListView<T: ListViewModel>: View {
    @ObservedObject var viewModel: T

    var body: some View {
        VStack {
            List(viewModel.items, rowContent: { item in
                Button(item.title, action: { viewModel.tap(item: item) })
            })
        }.onAppear(perform: viewModel.fetch)
            .navigationTitle(viewModel.title)
            .toolbar {
                if viewModel.isAddButtonVisible {
                    Button("add", action: viewModel.add)
                }
            }
    }
}

protocol ListItem {
    var title: String { get }
}

protocol ListViewModel: ObservableObject {
    associatedtype T: Identifiable, ListItem
    var items: [T] { get }
    var isAddButtonVisible: Bool { get }
    var title: String { get }
    func add()
    func fetch()
    func tap(item: T)
}
