import SwiftUI
import CoreData

struct NoteView<T: NoteViewModel>: View {
    @ObservedObject var viewModel: T
    @FocusState private var focused: Bool

    var body: some View {
        List {
            if viewModel.isEditMode {
                Section {
                    TextInput("Title", text: $viewModel.title)
                }
                ForEach(viewModel.fields) { fieldViewModel in
                    FieldSection(viewModel: fieldViewModel).focused($focused)
                }
                Section {
                    Button("Add", action: viewModel.add)
                }
            } else {
                Section {
                    Text(viewModel.title)
                }
                ForEach(viewModel.fields, content: FieldView.init)
            }
        }
        .onAppear(perform: viewModel.loadFields)
        .navigationBarBackButtonHidden(viewModel.navigationBarBackButtonHidden)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                if viewModel.isEditMode {
                    Button("Save", action: {
                        focused = false
                        viewModel.save()
                    })
                } else {
                    Button("Edit", action: viewModel.edit)
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                if viewModel.isEditMode {
                    Button("Cancel", action: viewModel.cancel)
                }
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}
