import SwiftUI

struct ListView<T: ListViewModel>: View {
    @ObservedObject var viewModel: T
    @State var lastErrorMessage = "" {
        didSet { isDisplayingError = true }
    }
    @State var isDisplayingError = false

    var body: some View {
        VStack {
            List(viewModel.items, rowContent: { item in
                Button(item.title, action: { viewModel.tap(item: item) })
            })
        }
        .onAppear {
            do {
                try viewModel.fetch()
            } catch {
                lastErrorMessage = error.localizedDescription
            }
        }
        .navigationTitle(viewModel.title)
        .toolbar {
            if viewModel.isAddButtonVisible {
                Button("add", action: viewModel.add)
            }
        }.alert("Error", isPresented: $isDisplayingError, actions: {
            Button("Close", action: {})
        }) {
            Text(lastErrorMessage)
        }
    }
}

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
