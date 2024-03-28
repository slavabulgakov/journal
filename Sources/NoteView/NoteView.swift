import SwiftUI
import CoreData

struct NoteView<T: NoteViewModel>: View {
    @ObservedObject var viewModel: T
    @FocusState private var focused: Bool

    var body: some View {
        List {
            if viewModel.isEditMode {
                Group {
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
                })
            } else {
                Group {
                    Section {
                        Text(viewModel.title)
                    }
                    ForEach(viewModel.fields, content: FieldView.init)
                }.onAppear {
                    viewModel.loadFields()
                }
            }
        }
        .onAppear(perform: {
            focused = viewModel.isEditMode
        })
        .navigationBarBackButtonHidden(viewModel.navigationBarBackButtonHidden)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                if viewModel.isEditMode {
                    Button("Save", action: { viewModel.save() })
                } else {
                    Button("Edit", action: { viewModel.edit() })
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                if viewModel.isEditMode {
                    Button("Cancel", action: { viewModel.cancel() })
                }
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}
