import SwiftUI

struct ActionLinksGalleryScreen: View {
    @StateObject private var viewModel = ActionLinksGalleryViewModel()
    @Environment(\.dismiss) private var dismiss
    var coordinator: ActionLinksGalleryCoordinator

    var body: some View {
        NavigationStack {
            List(viewModel.actionLinks, id: \.self) { url in
                Button(url.deletingPathExtension().lastPathComponent, action: {
                    coordinator.showImportContentView(PrefilledExternalContent([.fild: .fileURL(url)]))
                })
            }
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: { dismiss() })
                }
            })
            .navigationTitle("Action Links Gallery")
        }
        .errorAlert(error: $viewModel.error)
    }
}
