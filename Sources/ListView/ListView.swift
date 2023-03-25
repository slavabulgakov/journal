import SwiftUI

struct ListView<T: ListViewModel>: View {
    @ObservedObject var underlyingListViewModel: UnderlyingListViewModel<T>
    @ObservedObject var viewModel: T

    init(viewModel: T) {
        underlyingListViewModel = UnderlyingListViewModel(viewModel)
        self.viewModel = viewModel
    }

    var body: some View {
        VStack {
            List(viewModel.items, rowContent: { item in
                Button(item.title, action: { viewModel.tap(item: item) })
            })
        }
        .onAppear(perform: underlyingListViewModel.fetch)
        .navigationTitle(viewModel.title)
        .toolbar(content: {
            if viewModel.isAddButtonVisible {
                Button("add", action: viewModel.add)
            }
        })
        .errorAlert(error: $underlyingListViewModel.error)
    }
}
