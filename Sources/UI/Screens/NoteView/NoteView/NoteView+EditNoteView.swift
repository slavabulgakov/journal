import SwiftUI

extension NoteView {
    struct EditNoteView: View {
        @ObservedObject var viewModel: NoteViewModel.EditNoteViewModel
        @FocusState private var focusedField: AnyHashable?

        var body: some View {
            List {
                ForEach(viewModel.fields) { fieldViewModel in
                    EditFieldView(viewModel: fieldViewModel, focusedField: $focusedField)
                        .id(fieldViewModel.id)
                }
                .onMove { from, to in
                    viewModel.fields.move(fromOffsets: from, toOffset: to)
                }
                Menu {
                    Section {
                        if viewModel.areMenuCommandsLoaded {
                            ForEach(viewModel.menuCommands, id: \.self) { command in
                                Button(command.name, action: command.action)
                            }
                            Divider()
                        }
                        Button("Add new Action Link...", action: viewModel.addNewActionLinkField)
                            .onAppear(perform: viewModel.loadActionLinkMenuCommands)
                    } header: {
                        Text("Add more")
                    }
                } label: {
                    HStack {
                        Label("Add more", systemImage: "plus")
                        Spacer()
                        Image(systemName: "chevron.down")
                    }
                }
            }
            .listRowSpacing(10)
            .onAppear(perform: {
                viewModel.loadFields()
            })
            .onReceive(viewModel.$focusedField, perform: { field in
                focusedField = field
            })
            .errorAlert(error: $viewModel.error)
        }
    }
}
