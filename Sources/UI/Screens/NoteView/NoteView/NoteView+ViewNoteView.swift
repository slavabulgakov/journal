import SwiftUI

extension NoteView {
    struct ViewNoteView: View {
        @ObservedObject var viewModel: NoteViewModel.ViewNoteViewModel

        var body: some View {
            List {
                ForEach(viewModel.fields, content: FieldView.init)
            }
            .onAppear {
                viewModel.loadFields()
            }
            .errorAlert(error: $viewModel.error)
        }
    }
}
