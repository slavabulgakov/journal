import SwiftUI
import CoreData

struct NoteView: View, TitleView {
    @ObservedObject var viewModel: NoteViewModel
    var title: String { viewModel.title }

    var body: some View {
        Group {
            switch viewModel.mode {
            case .view(let viewModel):
                ViewNoteView(viewModel: viewModel)
            case .edit(let viewModel):
                EditNoteView(viewModel: viewModel)
            }
        }
        .navigationBarBackButtonHidden(viewModel.navigationBarBackButtonHidden)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                if viewModel.mode.isEditMode {
                    Button("Save", action: { viewModel.save() })
                } else {
                    Button("Edit", action: { viewModel.edit() })
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                if viewModel.mode.isEditMode {
                    Button("Cancel", action: { viewModel.cancel() })
                }
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}
