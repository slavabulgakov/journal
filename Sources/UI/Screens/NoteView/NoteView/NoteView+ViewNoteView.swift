import SwiftUI

extension NoteView {
    struct ViewNoteView: View {
        @ObservedObject var viewModel: NoteViewModel.ViewNoteViewModel

        var body: some View {
            List {
                Section(footer: Text(viewModel.datesText)) {
                    ForEach(viewModel.fields, content: FieldView.init)
                }
            }
            .onAppear {
                viewModel.loadFields()
            }
            .errorAlert(error: $viewModel.error)
        }
    }
}
