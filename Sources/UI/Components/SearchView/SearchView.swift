import SwiftUI

struct SearchView: View {
    @ObservedObject var viewModel: SearchViewModel

    init(viewModel: SearchViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        List(viewModel.items, rowContent: SearchListItemView.init)
            .onAppear(perform: viewModel.fetch)
            .errorAlert(error: $viewModel.error)
    }
}
