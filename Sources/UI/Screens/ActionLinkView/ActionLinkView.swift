import SwiftUI
import CoreData

struct ActionLinkView: View, TitleView {
    @ObservedObject var viewModel: ActionLinkViewModel
    var title: String { viewModel.title }

    var body: some View {
        VStack {
            List {
                Section {
                    TextInput("Title", text: $viewModel.title)
                }
                ForEach(viewModel.schemeListItems) { item in
                    Button(item.title, action: { item.tap() }).swipeActions {
                        Button("delete", action: {
                            withAnimation {
                                item.delete()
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
