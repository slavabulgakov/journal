import SwiftUI

struct NoteViewImportFieldsScreen: View {
    weak var coordinator: NoteViewImportFieldsScreenCoordinator?
    var viewModel: ExtractFieldsViewModel

    var body: some View {
        ExtractFieldsView(viewModel: viewModel, content: {})
            .toolbar(content: {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: {
                        viewModel.cancel()
                        coordinator?.dismissAndReturn(viewModel.selectedFields)
                    })
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel", action: {
                        viewModel.cancel()
                        coordinator?.dismiss()
                    })
                }
            })
    }
}
