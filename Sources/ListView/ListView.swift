import SwiftUI

struct ListView<T: ListViewModel>: View {
    @ObservedObject var viewModel: T

    init(viewModel: T) {
        self.viewModel = viewModel
    }

    var body: some View {
        List(viewModel.items, rowContent: { item in
            ListItemView(item: item, systemImage: viewModel.isFolderList ? "folder" : nil, tap: viewModel.tap)
                .swipeActions(content: { swipeActions(item: item) })
        })
        .onAppear(perform: viewModel.fetch)
        .navigationTitle(viewModel.title)
        .toolbar(content: {
            Button("add", action: viewModel.add)
        })
        .errorAlert(error: $viewModel.error)
        .show(alert: $viewModel.alert)
    }

    @ViewBuilder
    private func swipeActions(item: T.Item) -> some View {
        if item.canDelete {
            Button(role: .destructive, action: {
                viewModel.delete(item: item)
            }, label: { Label("delete", systemImage: "trash") })
        }
        if item.canEdit {
            Button(action: {
                viewModel.edit(item: item)
            }, label: { Label("edit", systemImage: "pencil") }).tint(.orange)
        }
    }
}
