import SwiftUI
import CoreData

struct EditFieldView: View {
    @ObservedObject var viewModel: EditFieldViewModel
    @FocusState.Binding var focusedField: UUID?
    @FocusState private var focusedCustomFieldDefinitionTextInput: String?

    var body: some View {
        HStack {
            Button(action: viewModel.delete, label: { Image(systemName: "trash") })
                .buttonStyle(.plain)
                .foregroundColor(.red)
            VStack {
                ClearButtonTextField(title: "Title", text: $viewModel.title)
                    .submitLabel(.next)
                    .onSubmit { focusedField = viewModel.id }
                Divider()
                makeValueView()
            }
        }
        .alert(error: $viewModel.error) {}
    }
    
    @ViewBuilder
    private func makeValueView() -> some View {
        switch viewModel.kind {
        case .phoneNumber(let value):
            InputWrapperView(viewModel: value) { text in
                TextInput("Phone number", isLabelShown: false, text: text)
                    .focused($focusedField, equals: viewModel.id)
                    .keyboardType(value.keyboard)
                    .textInputAutocapitalization(.never)
                    .submitLabel(.done)
            }
        case .customFieldDefinition(let customFieldDefinition):
            makeCustomFieldDefinitionInputs(customFieldDefinition)
        case .text(let value):
            InputWrapperView(viewModel: value) { value in
                TextEditorView(text: value)
                    .focused($focusedField, equals: viewModel.id)
            }
        case .attachment(let value):
            AttachmentView(viewModel: value)
        case .location(let lat, let lon):
            LocationView(lat: lat, lon: lon)
        case .unsupported:
            Text("Unsupported field type").foregroundStyle(.gray)
        }
    }

    private struct LocationView: View {
        private static let mapSnapshotService = MapSnapshotService()
        let lat: EditFieldViewModel.Kind.InputValueViewModel
        let lon: EditFieldViewModel.Kind.InputValueViewModel

        var body: some View {
            VStack(spacing: 8) {
                if let latitude = Double(lat.value), let longitude = Double(lon.value) {
                    LeftAlignedMapSnapshotView(
                        height: 110,
                        gradientColor: Color(.systemBackground),
                        reloadID: "\(lat.value),\(lon.value)"
                    ) { size, scale, isDark in
                        try await Self.mapSnapshotService.snapshot(
                            latitude: latitude,
                            longitude: longitude,
                            size: size,
                            scale: scale,
                            isDark: isDark
                        )
                    }
                }
                InputWrapperView(viewModel: lat) { text in
                    TextInput("Latitude", text: text)
                        .keyboardType(.decimalPad)
                        .textInputAutocapitalization(.never)
                }
                InputWrapperView(viewModel: lon) { text in
                    TextInput("Longitude", text: text)
                        .keyboardType(.decimalPad)
                        .textInputAutocapitalization(.never)
                }
            }
        }
    }

    @ViewBuilder
    fileprivate func makeCustomFieldDefinitionInputs(_ customFieldDefinition: EditFieldViewModel.Kind.CustomFieldDefinitionValue) -> some View {
        let values = customFieldDefinition.values
        let firstValueVariable = values.first?.variable
        let lastValueVariable = values.last?.variable
        let hasMultipleValues = values.count > 1
        if values.count == 0 {
            Text("There are no slots for values.")
        } else {
            ForEach(values, id: \.variable, content: { value in
                InputWrapperView(viewModel: value) { text in
                    TextInput(verbatim:  value.variable, isLabelShown: hasMultipleValues, text: text)
                        .focused($focusedField, equals: viewModel.id, when: value.variable == firstValueVariable)
                        .keyboardType(value.keyboard)
                        .textInputAutocapitalization(.never)
                        .submitLabel(value.variable == lastValueVariable ? .done : .next)
                        .focused($focusedCustomFieldDefinitionTextInput, equals: value.variable)
                        .onSubmit {
                            if let index = values.firstIndex(where: { $0.variable == value.variable }),
                               index + 1 < values.count {
                                focusedCustomFieldDefinitionTextInput = values[index + 1].variable
                            }
                        }
                }
                if value.variable != lastValueVariable {
                    Divider()
                }
            })
        }
    }
}
