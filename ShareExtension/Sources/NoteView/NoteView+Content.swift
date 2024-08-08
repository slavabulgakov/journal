import SwiftUI

extension NoteView {
    struct Content: View {
        @ObservedObject var viewModel: NoteViewModel

        var body: some View {
            switch viewModel.mode {
            case .edit(let viewModel):
                EditNoteView(viewModel: viewModel)
            }
        }
    }
}
