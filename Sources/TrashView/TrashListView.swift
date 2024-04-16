import SwiftUI

struct TrashListView: View {
    @ObservedObject var viewModel: TrashViewModel

    init(viewModel: TrashViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        List(viewModel.items, rowContent: { item in
            Button(item.title, action: { viewModel.tap(item: item) })
                .swipeActions(content: { swipeActions(item: item) })
        })
        .onAppear(perform: viewModel.fetch)
        .navigationTitle(viewModel.title)
        .errorAlert(error: $viewModel.error)
    }

    @ViewBuilder
    private func swipeActions(item: TrashItem) -> some View {
        Button(role: .destructive, action: {
            viewModel.delete(item: item)
        }, label: { Label("delete", systemImage: "trash") })
        Button(action: {
            viewModel.recover(item: item)
        }, label: { Label("recover", systemImage: "arrow.up.trash") }).tint(.purple)
    }
}
