import SwiftUI
import CoreData

struct EditFieldView: View {
    @ObservedObject var viewModel: EditFieldViewModel
    @State private var actionSheetIsShown = false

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
            if viewModel.isPasteButtonShown {
                Button(
                    action: viewModel.paste,
                    label: { Image(systemName: "square.and.arrow.down") }
                )
                .buttonStyle(.plain)
                .foregroundColor(.blue)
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
                    InputWrapperView(viewModel: value) {
                        TextInput(value.variable, text: $0).keyboardType(value.keyboard)
                    }
                    if value.variable != link.values.last?.variable {
                        Divider()
                    }
                })
            }
        case .text(let value):
            InputWrapperView(viewModel: value) {
                TextInput("Text", text: $0)
            }
        case .number(let value):
            InputWrapperView(viewModel: value) {
                TextInput("Number", text: $0)
            }
        case .note(let value):
            InputWrapperView(viewModel: value) {
                TextEditor(text: $0).frame(minHeight: 50)
            }
        case .attachment(let value):
            AttachmentView(viewModel: value)
        case .unsupported:
            EmptyView()
        }
    }
}
