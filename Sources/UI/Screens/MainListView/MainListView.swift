import SwiftUI

struct MainListView: View {
    private let viewModel: MainListViewModel

    init(viewModel: MainListViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        List(viewModel.items) { item in
            Button(item.title, action: {
                viewModel.tap(item: item)
            })
        }
        .navigationTitle(viewModel.title)
    }
}
