import SwiftUI

extension NoteView {
    struct ViewNoteView: View {
        @ObservedObject var viewModel: NoteViewModel.ViewNoteViewModel

        var body: some View {
            List {
                Section {
                    Text(viewModel.title)
                }
                ForEach(viewModel.fields, content: FieldView.init)
            }
            .onAppear {
                viewModel.loadFields()
            }
            .errorAlert(error: $viewModel.error)
        }
    }
}
