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
                ForEach(viewModel.fields) { fieldViewModel in
                    EditFieldView(viewModel: fieldViewModel)
                }
                .onMove { from, to in
                    viewModel.fields.move(fromOffsets: from, toOffset: to)
                }
                Menu {
                    ForEach(viewModel.kinds, id: \.self) { kind in
                        Button(kind.description) {
                            viewModel.addField(with: kind)
                        }
                    }
                    Button("Add new Action Link...", action: viewModel.addNewActionLinkField)
                } label: {
                    HStack {
                        Label("add more", systemImage: "plus")
                        Spacer()
                        Image(systemName: "chevron.down")
                    }
                }
            }
            .listRowSpacing(10)
            .onAppear(perform: {
                viewModel.loadFields()
                focused = true
            })
            .errorAlert(error: $viewModel.error)
        }
    }
}
