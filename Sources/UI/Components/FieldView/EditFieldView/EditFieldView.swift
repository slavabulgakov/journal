import SwiftUI
import CoreData

protocol InputWrapperViewModel: ObservableObject {
    associatedtype T
    var value: T { get set }
}

struct EditFieldView: View {
    struct InputWrapper<InputView: View, ViewModel: InputWrapperViewModel>: View {
        @ObservedObject var viewModel: ViewModel
        @ViewBuilder private let makeInputView: (Binding<ViewModel.T>) -> InputView

        init(viewModel: ViewModel, @ViewBuilder makeInputView: @escaping (Binding<ViewModel.T>) -> InputView) {
            self.viewModel = viewModel
            self.makeInputView = makeInputView
        }

        var body: some View {
            makeInputView($viewModel.value)
        }
    }
    @ObservedObject var viewModel: EditFieldViewModel
    @State private var actionSheetIsShown = false
    @State private var filePickerIsShown = false
    @State private var attachmentActionSheetIsShown = false
    @State private var photoPickerIsShown = false
    @State private var settingsAlertIsShown = false
    @State private var cameraIsShown = false

    var body: some View {
        Section {
            TextInput("Title", text: $viewModel.title)
            HStack {
                makeSelectKindButton()
                Spacer()
                if case .actionLink = viewModel.kind {
                    Button(action: viewModel.fill, label: { Image(systemName: "doc.on.clipboard") }).buttonStyle(.bordered)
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
                ForEach(link.values, content: { value in
                    InputWrapper(viewModel: value) {
                        TextInput(value.variable, text: $0).keyboardType(value.keyboard)
                    }
                })
            }
        case .text(let value):
            InputWrapper(viewModel: value) {
                TextInput("Text", text: $0)
            }
        case .number(let value):
            InputWrapper(viewModel: value) {
                TextInput("Number", text: $0)
            }
        case .note(let value):
            InputWrapper(viewModel: value) {
                TextEditor(text: $0).frame(minHeight: 50)
            }
        case .attachment(let value):
            InputWrapper(viewModel: value) {
                if #available(iOS 16.0, *) {
                    makeImportAttachmentButton(value: $0)
                } else {
                    Text("Not supported")
                }
            }
        case .unsupported:
            EmptyView()
        }
    }
    
    @available(iOS 16.0, *)
    @ViewBuilder
    private func makeImportAttachmentButton(value: Binding<Attachment?>) -> some View {
        Button {
            attachmentActionSheetIsShown.toggle()
        } label: {
            Text(value.wrappedValue?.fileName ?? "Add attachment...")
        }.confirmationDialog("Add attachment", isPresented: $attachmentActionSheetIsShown) {
            Button("File...") {
                filePickerIsShown.toggle()
            }
            Button("Photo...") {
                viewModel.requestGalleryAuthorizationIfNeeded(onSuccess: { photoPickerIsShown.toggle() }, onDenied: { settingsAlertIsShown.toggle() })
            }
            Button("Camera...") {
                cameraIsShown.toggle()
            }
        }
        .fileImporter(isPresented: $filePickerIsShown, allowedContentTypes: [.item], allowsMultipleSelection: false, onCompletion: viewModel.addAttachmentIfNeeded)
        .photosPicker(isPresented: $photoPickerIsShown, onCompletion: viewModel.addAttachmentIfNeeded)
        .fullScreenCover(isPresented: $cameraIsShown, content: { ImagePicker(completion: viewModel.addAttachmentIfNeeded).ignoresSafeArea(.all) })
        .alert("The gallery access required", isPresented: $settingsAlertIsShown, actions: {
            Button("Yes", action: { viewModel.openSettingsApp() })
            Button("No", action: {})
        }, message: {
            Text("You have not given permission to access the gallery. To be able to use this function, you must reactivate the permission in your settings. Please note that the app will restart after changing the authorization and your previous entries will be lost. Do you want to go to the settings?")
        })
    }
}
