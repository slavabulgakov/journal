import SwiftUI
import CoreData

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel

    var body: some View {
        Content(viewModel: viewModel)
            .navigationBarBackButtonHidden(viewModel.navigationBarBackButtonHidden)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if viewModel.isEditMode {
                        Button("Save", action: { viewModel.save() })
                    } else {
                        Button("Edit", action: { viewModel.edit() })
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    if viewModel.isCancelButtonShown {
                        Button("Cancel", action: { viewModel.cancel() })
                    }
                }
            })
            .environment(\.editMode, viewModel.isEditMode ? .constant(.active) : .constant(.inactive))
            .errorAlert(error: $viewModel.error)
    }
}
