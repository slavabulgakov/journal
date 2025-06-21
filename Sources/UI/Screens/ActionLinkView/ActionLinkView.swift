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

                Section("Schemes") {
                    ForEach(viewModel.schemeListItems, id: \.id) { item in
                        makeRow(title: item.title, tap: item.tap, delete: item.delete)
                    }
                    if viewModel.isEditable {
                        Button("Add scheme", systemImage: "plus", role: nil, action: viewModel.addScheme)
                    }
                }

                Section("Regexes") {
                    ForEach(viewModel.regexListItems, id: \.self) { regex in
                        makeRow(title: regex, tap: {
                            viewModel.editRegex(regex)
                        }, delete: {
                            viewModel.deleteRegex(regex)
                        })
                    }
                    if viewModel.isEditable {
                        Button("Add regex", systemImage: "plus", role: nil, action: { viewModel.addRegex() })
                    }
                }

                Section("Select Keyboard Type for Each Field") {
                    if viewModel.keyboardPickers.isEmpty {
                        Text("Fields were not found").foregroundStyle(.gray)
                    } else {
                        ForEach(viewModel.keyboardPickers, content: KeyboardPickerView.init)
                    }
                }
                .disabled(!viewModel.isEditable)

                Section {
                    HStack {
                        Button(viewModel.transformationsRowText, role: nil, action: viewModel.showTransformations)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.gray)
                    }
                }
                .disabled(!viewModel.isEditable)
            }
        }
        .navigationTitle("Action Link")
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                if viewModel.isEditable {
                    Button(action: viewModel.export, label: {
                        Image(systemName: "square.and.arrow.up")
                    })
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", action: { viewModel.saveButtonTap() }).disabled(viewModel.isSaved)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                if viewModel.isModal {
                    Button("Cancel", action: { viewModel.cancel() })
                }
            }
        })
        .errorAlert(error: $viewModel.error)
    }

    private func makeRow(title: String, tap: @escaping () -> Void, delete: @escaping () -> Void) -> some View {
        Button(title, action: tap).swipeActions {
            if viewModel.isEditable {
                Button("delete", action: {
                    withAnimation {
                        delete()
                    }
                }).tint(.red)
            }
        }
        .disabled(!viewModel.isEditable)
    }
}
