import SwiftUI
import CoreData

struct CustomFieldDefinitionView: View {
    @StateObject var viewModel: CustomFieldDefinitionViewModel
    @FocusState private var focused: Bool

    init(mode: CustomFieldDefinitionViewModel.Mode, coordinator: CustomFieldDefinitionViewCoordinatorProtocol, serviceLocator: ServiceLocator) {
        let vm = serviceLocator.make(factory: CustomFieldDefinitionViewModel.init, parameters: mode, coordinator)
        _viewModel = StateObject(wrappedValue: vm)
    }

    var body: some View {
        VStack {
            List {
                Section {
                    ClearButtonTextField(title: "Title", text: $viewModel.name)
                    if viewModel.isIdentifierInputShown {
                        ClearButtonTextField(title: "Identifier", text: $viewModel.identifier)
                            .focused($focused)
                            .keyboardType(.asciiCapable)
                    }
                } footer: {
                    Group {
                        if viewModel.isIdentifierInputShown {
                            Text("Enter your own unique identifier. [Keep original...](change)\nIdentifier is used to relate this field definition to a field in a note.")
                        } else {
                            Text("Identifier: \"`\(viewModel.identifier)`\". [Change...](change)\nIdentifier is used to relate this field definition to a field in a note.")
                        }
                    }
                    .environment(\.openURL, OpenURLAction(handler: {
                        focused = true
                        return viewModel.open(url: $0)
                    }))
                }

                Section(
                    header: Text("Actions"),
                    footer: Text("The field actions list is displayed by tapping \(Image(systemName: "ellipsis.circle")) inside a field in the note.")
                ) {
                    ForEach(viewModel.actionListItems) { item in
                        makeRow(title: item.title, subtitle: item.subtitle, tap: item.tap, delete: item.delete)
                    }
                    if viewModel.isEditable {
                        Button("Add field action", systemImage: "plus", role: nil, action: viewModel.addAction)
                    }
                }

                Section(
                    header: Text("Regular expressions"),
                    footer: Text("The regular expression identifies fields and their attribute values in imported text.")
                ) {
                    ForEach(viewModel.regexListItems, id: \.self) { regex in
                        makeRow(title: regex, tap: {
                            viewModel.editRegex(regex)
                        }, delete: {
                            viewModel.deleteRegex(regex)
                        })
                    }
                    if viewModel.isEditable {
                        Button("Add regular expression", systemImage: "plus", role: nil, action: { viewModel.addRegex() })
                    }
                }

                Section(
                    header: Text("Field attributes keyboard type"),
                    footer: Text("Each field attribute can have its own keyboard type. When entering a value for a field attribute, the keyboard of the selected type will be used.")
                ) {
                    if viewModel.keyboardPickers.isEmpty {
                        Text("Field attributes were not found").foregroundStyle(.gray)
                    } else {
                        ForEach(viewModel.keyboardPickers, content: KeyboardPickerView.init)
                            .disabled(viewModel.isKeyboardPickerDisabled)
                    }
                }
                .disabled(!viewModel.isEditable)

                if let datesText = viewModel.datesText {
                    Section(footer: Text(datesText)) {}
                }
            }
        }
        .navigationTitle("Field")
        .navigationBarBackButtonHidden(viewModel.isCancelButtonShown)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                if viewModel.exportEnabled {
                    Button(action: viewModel.export, label: {
                        Image(systemName: "square.and.arrow.up")
                    })
                }
            }
            if #available(iOS 26.0, *) {
                ToolbarSpacer(.fixed, placement: .navigationBarTrailing)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", systemImage: "checkmark", action: { viewModel.saveButtonTap() })
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.isSaveDisabled)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                if viewModel.isCancelButtonShown {
                    Button("Cancel", systemImage: "xmark", action: { viewModel.cancel() })
                }
            }
        })
        .alert(error: $viewModel.error) {}
        .onAppear(perform: viewModel.trackSeenEvent)
    }

    private func makeRow(title: String, subtitle: String, tap: @escaping () -> Void, delete: @escaping () -> Void) -> some View {
        Button {
            tap()
        } label: {
            VStack(alignment: .leading) {
                Text(title)
                    .foregroundStyle(Color(.label))
                    .font(.headline)
                Text(subtitle)
                    .foregroundStyle(.secondary)
                    .font(.subheadline)
            }
        }
        .disabled(!viewModel.isEditable)
        .lineLimit(2)
        .foregroundStyle(Color(.label))
        .swipeActions {
            if viewModel.isEditable {
                Button("Delete", action: {
                    withAnimation {
                        delete()
                    }
                }).tint(.red)
            }
        }
    }

    private func makeRow(title: String, tap: @escaping () -> Void, delete: @escaping () -> Void) -> some View {
        Button(title, action: tap)
            .swipeActions {
                if viewModel.isEditable {
                    Button("Delete", action: {
                        withAnimation {
                            delete()
                        }
                    }).tint(.red)
                }
            }
            .disabled(!viewModel.isEditable)
            .lineLimit(2)
            .foregroundStyle(Color(.label))
    }
}
