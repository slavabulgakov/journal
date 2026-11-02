import SwiftUI

struct NoteViewImportFieldsScreen: View {
    weak var coordinator: NoteViewImportFieldsScreenCoordinator?
    var viewModel: ExtractFieldsViewModel

    var body: some View {
        ExtractFieldsView(viewModel: viewModel, content: {})
            .toolbar(content: {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark", action: {
                        viewModel.cancel()
                        coordinator?.dismissAndReturn(viewModel.selectedFields)
                    })
                    .buttonStyle(.borderedProminent)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel", systemImage: "xmark", action: {
                        viewModel.cancel()
                        coordinator?.dismiss()
                    })
                }
            })
    }
}
