import SwiftUI
import CoreData

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel
    @FocusState private var focused: Bool

    var body: some View {
        List {
            switch viewModel.mode {
            case .view:
                Section {
                    Text(viewModel.title)
                }
                ForEach(viewModel.fields, content: FieldView.init)
            case .add, .edit:
                Section {
                    TextInput("Title", text: $viewModel.title)
                }
                ForEach(viewModel.fields) { fieldViewModel in
                    FieldSection(viewModel: fieldViewModel).focused($focused)
                }
                Section {
                    Button("Add", action: viewModel.add)
                }
            }
        }
        .onAppear(perform: viewModel.loadFields)
        .navigationBarBackButtonHidden(viewModel.mode == .edit)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                switch viewModel.mode {
                case .add, .edit:
                    Button("Save", action: {
                        focused = false
                        viewModel.save()
                    })
                case .view:
                    Button("Edit", action: viewModel.edit)
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                switch viewModel.mode {
                case .add, .edit:
                    Button("Cancel", action: viewModel.cancel)
                case .view:
                    EmptyView()
                }
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}
