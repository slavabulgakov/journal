import SwiftUI

struct DebugDuplicationView: View {
    @ObservedObject var viewModel: DebugDuplicationViewModel

    init(viewModel: DebugDuplicationViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        List(viewModel.items, rowContent: { item in
            DebugDuplicationListItemView(item: item)
        })
        .onAppear(perform: viewModel.fetch)
        .toolbar(content: {
            Button("Add", action: viewModel.add)
        })
        .errorAlert(error: $viewModel.error)
    }
}
