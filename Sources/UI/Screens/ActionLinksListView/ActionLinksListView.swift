import SwiftUI

struct ActionLinksListView: View {
    @ObservedObject var viewModel: ActionLinksListViewModel

    var body: some View {
        ListView<ActionLinkListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headers: viewModel.headers,
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            viewContext: viewModel.viewContext
        )
        .toolbar(content: {
            Button("Add", action: viewModel.add)
        })
        .errorAlert(error: $viewModel.error)
    }
}
