import SwiftUI
import CoreData

struct ActionLinkView: View {
    @ObservedObject var viewModel: ActionLinkViewModel

    var body: some View {
        VStack {
            List {
                Section {
                    TextInput("Title", text: $viewModel.title)
                }
                ForEach(viewModel.schemes) { item in
                    Button(item.title, action: { viewModel.edit(item: item) }).swipeActions {
                        Button("delete", action: {
                            withAnimation {
                                viewModel.deleteScheme(item: item)
                            }
                        }).tint(.red)
                    }
                }
                Section {
                    Button("Add scheme", action: { viewModel.addScheme() })
                }
                
                Section {
                    ForEach(viewModel.keyboardPickers, content: KeyboardPickerView.init)
                }
            }
        }
        .onAppear(perform: viewModel.fetch)
        .navigationTitle("Action Link")
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", action: { viewModel.saveButtonTap() }).disabled(viewModel.isSaved)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                if !viewModel.isEditMode {
                    Button("Cancel", action: { viewModel.cancel() })
                }
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}
