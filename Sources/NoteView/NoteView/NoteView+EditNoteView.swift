import SwiftUI

extension NoteView {
    struct EditNoteView: View {
        @ObservedObject var viewModel: NoteViewModel.EditNoteViewModel
        @FocusState private var focused: Bool

        var body: some View {
            List {
                Section {
                    TextInput("Title", text: $viewModel.title).focused($focused)
                }
                ForEach(viewModel.editFields) { fieldViewModel in
                    EditFieldView(viewModel: fieldViewModel)
                }
                Section {
                    Button("Add", action: { viewModel.add() })
                }
            }.onAppear(perform: {
                viewModel.loadEditFields()
                focused = true
            })
        }
    }
}
