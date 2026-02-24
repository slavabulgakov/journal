import SwiftUI
import CoreData

struct EditFieldView: View {
    @ObservedObject var viewModel: EditFieldViewModel
    @FocusState.Binding var focusedField: AnyHashable?

    var body: some View {
        HStack {
            Button(action: viewModel.delete, label: { Image(systemName: "trash") })
                .buttonStyle(.plain)
                .foregroundColor(.red)
            VStack {
                TextInput("Title", text: $viewModel.title)
                Divider()
                makeValueView()
            }
        }
        .errorAlert(error: $viewModel.error)
    }
    
    @ViewBuilder
    private func makeValueView() -> some View {
        switch viewModel.kind {
        case .actionLink(let link):
            if link.values.count == 0 {
                Text("There is no slots for values.")
            } else {
                ForEach(link.values, id: \.variable, content: { value in
                    InputWrapperView(viewModel: value) { text in
                        Group {
                            if value.variable == link.values.first?.variable {
                                TextInput(value.variable, text: text)
                                    .focused($focusedField, equals: viewModel.id)
                            } else {
                                TextInput(value.variable, text: text)
                            }
                        }
                        .keyboardType(value.keyboard)
                        .textInputAutocapitalization(.never)
                    }
                    if value.variable != link.values.last?.variable {
                        Divider()
                    }
                })
            }
        case .text(let value):
            InputWrapperView(viewModel: value) {
                TextInput("Text", text: $0)
                    .focused($focusedField, equals: viewModel.id)
            }
        case .note(let value):
            InputWrapperView(viewModel: value) {
                TextEditor(text: $0).frame(minHeight: 100)
                    .focused($focusedField, equals: viewModel.id)
            }
        case .attachment(let value):
            AttachmentView(viewModel: value)
        case .unsupported:
            Text("Unsupported field type").foregroundStyle(.gray)
        }
    }
}
