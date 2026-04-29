import SwiftUI
import CoreData

struct CustomFieldDefinitionView: View {
    @StateObject var viewModel: CustomFieldDefinitionViewModel

    init(mode: CustomFieldDefinitionViewModel.Mode, coordinator: CustomFieldDefinitionViewCoordinatorProtocol, serviceLocator: ServiceLocator) {
        let vm = serviceLocator.make(factory: CustomFieldDefinitionViewModel.init, parameters: mode, coordinator)
        _viewModel = StateObject(wrappedValue: vm)
    }

    var body: some View {
        VStack {
            List {
                Section {
                    TextInput("Name", text: $viewModel.name)
                }

                Section(content: {
                    ForEach(viewModel.actionListItems) { item in
                        makeRow(title: item.title, tap: item.tap, delete: item.delete)
                    }
                    if viewModel.isEditable {
                        Button("Add field action", systemImage: "plus", role: nil, action: viewModel.addAction)
                    }
                }, header: {
                    Text("Field actions")
                })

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
                        Button(viewModel.transformConfigRowText, role: nil, action: viewModel.showTransformConfigView)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.gray)
                    }
                }
                .disabled(!viewModel.isEditable)
                if let datesText = viewModel.datesText {
                    Section(footer: Text(datesText)) {}
                }
            }
        }
        .navigationTitle(viewModel.navigationTitle)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                if viewModel.exportEnabled {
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
