import SwiftUI

struct ActionLinksListView: View {
    @ObservedObject var viewModel: ActionLinksListViewModel

    var body: some View {
        ListView<ActionLinkListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headers: viewModel.headers,
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: viewModel.onDelete,
            viewContext: viewModel.viewContext
        )
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu("More", systemImage: "ellipsis") {
                    Button("Add", systemImage: "plus", action: viewModel.add)
                    Button("Import", systemImage: "square.and.arrow.down", action: viewModel.showGallery)
                }
            }
        })
        .alert("Are you sure?", isPresented: $viewModel.isActionLinkDeleting, actions: {
            Button("Delete", role: .destructive, action: viewModel.delete)
        }, message: {
            Text("Action Link will be permanently deleted.")
        })
        .errorAlert(error: $viewModel.error)
    }
}
