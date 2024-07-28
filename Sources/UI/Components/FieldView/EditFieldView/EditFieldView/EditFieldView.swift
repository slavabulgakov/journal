import SwiftUI
import CoreData

protocol InputWrapperViewModel: ObservableObject {
    associatedtype T
    var value: T { get set }
}

struct EditFieldView: View {
    @ObservedObject var viewModel: EditFieldViewModel
    @State private var actionSheetIsShown = false
    @State var filePickerIsShown = false
    @State var attachmentActionSheetIsShown = false
    @State var photoPickerIsShown = false
    @State var settingsAlertIsShown = false
    @State var cameraIsShown = false

    var body: some View {
        Section {
            TextInput("Title", text: $viewModel.title)
            HStack {
                makeSelectKindButton()
                Spacer()
                if viewModel.isPasteButtonShown {
                    Button(
                        action: viewModel.paste,
                        label: { Image(systemName: "square.and.arrow.down") }
                    ).buttonStyle(.bordered)
                }
            }
            makeValueView()
        }
        .swipeActions {
            Button(role: .destructive, action: viewModel.delete, label: { Label("delete", systemImage: "trash") })
        }
        .errorAlert(error: $viewModel.error)
    }
    
    @ViewBuilder
    private func makeSelectKindButton() -> some View {
        Button(viewModel.kind.description) {
            actionSheetIsShown = true
        }.confirmationDialog("Select", isPresented: $actionSheetIsShown) {
            ForEach(viewModel.kinds, id: \.self) { kind in
                Button(kind.description) {
                    viewModel.kind = kind
                }
            }
            Button("Add new Action Link...", action: viewModel.addActionLink)
        }.tint(viewModel.color)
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
            InputWrapperView(viewModel: value) {
                makeImportAttachmentButton(value: $0)
            }
        case .unsupported:
            EmptyView()
        }
    }
}
