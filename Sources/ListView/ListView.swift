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
            if viewModel.isFolderList {
                Button(action: { viewModel.tap(item: item) },
                       label: { Label(item.title, systemImage: "folder")})
                .swipeActions(content: { swipeActions(item: item) })
            } else {
                Button(item.title, action: { viewModel.tap(item: item) })
                .swipeActions(content: { swipeActions(item: item) })
            }
        })
        .onAppear(perform: underlyingListViewModel.fetch)
        .navigationTitle(viewModel.title)
        .toolbar(content: {
            Button("add", action: viewModel.add)
        })
        .errorAlert(error: $underlyingListViewModel.error)
    }

    @ViewBuilder
    private func swipeActions(item: T.Item) -> some View {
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
}
