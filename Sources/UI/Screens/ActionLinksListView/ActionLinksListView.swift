import SwiftUI

struct ActionLinksListView: View {
    @ObservedObject var viewModel: ActionLinksListViewModel
    @State private var deletingActionLink: ActionLink?

    var body: some View {
        ListView<ActionLinkListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headers: viewModel.headers,
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: { deletingActionLink = $0 },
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
        .alert("Are you sure?", isPresented: .constant(deletingActionLink != nil), actions: {
            Button("Delete", role: .destructive) {
                guard let deletingActionLink else { return }
                viewModel.delete(deletingActionLink)
            }
        }, message: {
            Text("Action Link will be permanently deleted.")
        })
        .errorAlert(error: $viewModel.error)
    }
}
