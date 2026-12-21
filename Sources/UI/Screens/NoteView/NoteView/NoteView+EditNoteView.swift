import SwiftUI

extension NoteView {
    struct EditNoteView: View {
        @ObservedObject var viewModel: NoteViewModel.EditNoteViewModel
        @FocusState private var focusedField: UUID?

        var body: some View {
            List {
                ForEach(viewModel.fields) { editFieldItem in
                    switch editFieldItem {
                    case .map(let editFieldMapViewModel):
                        EditFieldMapView(viewModel: editFieldMapViewModel)
                    case .regular(let editFieldViewModel):
                        EditFieldView(viewModel: editFieldViewModel, focusedField: $focusedField)
                    }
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
                        Button("Import fields...", action: viewModel.importFields)
                        Button("Add new field...", action: viewModel.addNewCustomFieldDefinition)
                            .onAppear(perform: viewModel.loadCustomFieldMenuCommands)
                    } header: {
                        Text("Add field")
                    }
                } label: {
                    HStack {
                        Label("Add field", systemImage: "plus")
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
            .alert(error: $viewModel.error) {}
        }
    }
}
