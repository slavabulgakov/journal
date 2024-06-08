import SwiftUI

struct ListView<T: ListViewModel>: View, TitleView {
    @ObservedObject var viewModel: T
    var title: String { viewModel.title }

    init(viewModel: T) {
        self.viewModel = viewModel
    }

    var body: some View {
        List(viewModel.items, rowContent: ListItemView.init)
            .onAppear(perform: viewModel.fetch)
            .navigationTitle(viewModel.title)
            .toolbar(content: {
                Button("Add", action: { viewModel.add() })
            })
            .errorAlert(error: $viewModel.error)
    }
}
