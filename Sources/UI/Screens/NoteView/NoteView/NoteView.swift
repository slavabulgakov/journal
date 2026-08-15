import SwiftUI
import CoreData

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel

    var body: some View {
        Content(viewModel: viewModel)
            .onAppear(perform: viewModel.trackSeenEvent)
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
            .environment(\.editMode, .constant(viewModel.isEditMode ? .active : .inactive))
            .errorAlert(error: $viewModel.error)
    }
}
