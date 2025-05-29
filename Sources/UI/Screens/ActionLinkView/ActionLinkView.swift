import SwiftUI
import CoreData

struct ActionLinkView: View {
    @ObservedObject var viewModel: ActionLinkViewModel
    let isEditMode: Bool

    var body: some View {
        VStack {
            List {
                Section {
                    TextInput("Title", text: $viewModel.title)
                }
                Section("Schemes") {
                    ForEach(viewModel.schemeListItems) { item in
                        Button(item.title, action: { item.tap() }).swipeActions {
                            Button("delete", action: {
                                withAnimation {
                                    item.delete()
                                }
                            }).tint(.red)
                        }
                    }
                    Button("Add scheme", systemImage: "plus", role: nil, action: viewModel.addScheme)
                }
                Section("Regexes") {
                    ForEach(viewModel.regexListItems, id: \.self) { regex in
                        Button(regex, action: { viewModel.editRegex(regex) }).swipeActions {
                            Button("delete", action: {
                                withAnimation {
                                    viewModel.deleteRegex(regex)
                                }
                            }).tint(.red)
                        }
                    }
                    Button("Add regex", systemImage: "plus", role: nil, action: { viewModel.addRegex() })
                }
                Section("Select Keyboard Type for Each Field") {
                    if viewModel.keyboardPickers.isEmpty {
                        Text("Fields were not found").foregroundStyle(.gray)
                    } else {
                        ForEach(viewModel.keyboardPickers, content: KeyboardPickerView.init)
                    }
                }
                Section {
                    HStack {
                        Button(viewModel.transformationsRowText, role: nil, action: viewModel.showTransformations)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.gray)
                    }
                }
            }
        }
        .navigationTitle("Action Link")
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: viewModel.export, label: {
                    Image(systemName: "square.and.arrow.up")
                }).disabled(viewModel.exportDisabled)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", action: { viewModel.saveButtonTap() }).disabled(viewModel.isSaved)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                if !isEditMode {
                    Button("Cancel", action: { viewModel.cancel() })
                }
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}
