import SwiftUI

struct ListView<T: ListViewModel>: View {
    @ObservedObject var underlyingListViewModel: UnderlyingListViewModel<T>
    @ObservedObject var viewModel: T

    init(viewModel: T) {
        underlyingListViewModel = UnderlyingListViewModel(viewModel)
        self.viewModel = viewModel
    }

    var body: some View {
        List(viewModel.items, rowContent: { item in
            Button(item.title, action: { viewModel.tap(item: item) }).swipeActions {
                if item.canDelete {
                    Button(role: .destructive, action: {
                        underlyingListViewModel.delete(item: item)
                    }, label: { Label("delete", systemImage: "trash") })
                }
                if item.canEdit {
                    Button(action: {
                        viewModel.edit(item: item)
                    }, label: { Label("edit", systemImage: "pencil") }).tint(.orange)
                }
            }
        })
        .onAppear(perform: underlyingListViewModel.fetch)
        .navigationTitle(viewModel.title)
        .toolbar(content: {
            Button("add", action: viewModel.add)
        })
        .errorAlert(error: $underlyingListViewModel.error)
    }
}
