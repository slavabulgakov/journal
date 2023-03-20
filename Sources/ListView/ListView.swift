import SwiftUI

struct ListView<T: ListViewModel>: View {
    @ObservedObject var underlyingListViewModel: UnderlyingListViewModel<T>

    init(viewModel: T) {
        underlyingListViewModel = UnderlyingListViewModel(viewModel)
    }

    var body: some View {
        VStack {
            List(underlyingListViewModel.viewModel.items, rowContent: { item in
                Button(item.title, action: { underlyingListViewModel.viewModel.tap(item: item) })
            })
        }
        .onAppear(perform: underlyingListViewModel.fetch)
        .navigationTitle(underlyingListViewModel.viewModel.title)
        .toolbar(content: {
            if underlyingListViewModel.viewModel.isAddButtonVisible {
                Button("add", action: underlyingListViewModel.viewModel.add)
            }
        })
        .alert("Error", isPresented: $underlyingListViewModel.isDisplayingError, actions: {
            Button("Close", action: {})
        }) {
            Text(underlyingListViewModel.lastErrorMessage)
        }
    }
}
