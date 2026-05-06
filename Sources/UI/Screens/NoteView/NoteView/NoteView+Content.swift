import SwiftUI

extension NoteView {
    struct Content: View {
        @ObservedObject var viewModel: NoteViewModel

        var body: some View {
            switch viewModel.mode {
            case .view(let viewNoteViewModel):
                ViewNoteView(viewModel: viewNoteViewModel)
                    .modifier(KeyboardInputModified(text: $viewModel.text, addText: viewModel.addTextField))
            case .edit(let viewModel):
                EditNoteView(viewModel: viewModel)
            }
        }
    }
}
