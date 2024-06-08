import SwiftUI

struct TrashListView: View, TitleView {
    @ObservedObject var viewModel: TrashViewModel
    var title: String { viewModel.title }

    init(viewModel: TrashViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        List(viewModel.items, rowContent: { item in
            Button(action: { viewModel.tap(item: item) }, label: {
                VStack(alignment: .leading) {
                    Text(item.title)
                    HStack {
                        Image(systemName: "folder")
                        Text(item.templateName)
                    }
                }
            })
            .swipeActions(content: { swipeActions(item: item) })
        })
        .onAppear(perform: viewModel.fetch)
        .navigationTitle(viewModel.title)
        .errorAlert(error: $viewModel.error)
    }

    @ViewBuilder
    private func swipeActions(item: TrashViewModel.TrashItem) -> some View {
        Button(role: .destructive, action: {
            viewModel.delete(item: item)
        }, label: { Label("delete", systemImage: "trash") })
        Button(action: {
            viewModel.recover(item: item)
        }, label: { Label("recover", systemImage: "arrow.up.trash") }).tint(.purple)
    }
}
