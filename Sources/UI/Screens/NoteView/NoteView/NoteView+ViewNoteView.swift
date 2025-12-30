import SwiftUI

extension NoteView {
    struct ViewNoteView: View {
        @ObservedObject var viewModel: NoteViewModel.ViewNoteViewModel

        var body: some View {
            List {
                Section {
                    ForEach(viewModel.fields, content: FieldView.init)
                }
                Section(footer: Text(viewModel.datesText)) {}
            }
            .onAppear {
                viewModel.loadFields()
            }
            .errorAlert(error: $viewModel.error)
        }
    }
}
