import SwiftUI
import CoreData

struct FieldSection: View {
    @ObservedObject var viewModel: FieldViewModel
    @State private var actionSheetIsShown = false
    @State private var filePickerIsShown = false
    @State private var attachmentActionSheetIsShown = false
    @State private var photoPickerIsShown = false
    @State private var settingsAlertIsShown = false
    @State private var cameraIsShown = false

    var body: some View {
        Section {
            TextInput("Title", text: $viewModel.title)
            makeSelectKindButton()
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
            ForEach(viewModel.kinds) { kind in
                Button(kind.description) {
                    viewModel.kind = kind
                }
            }
            Button("Add field...", action: viewModel.addCustomField)
        }.tint(viewModel.color)
    }
    
    @ViewBuilder
    private func makeValueView() -> some View {
        switch viewModel.kind {
        case .custom(_, let values):
            if values.count == 0 {
                Text("There is no slots for values.")
            } else {
                ForEach(values, content: { value in
                    TextInput("Value", text: value.$text).keyboardType(value.keyboard)
                })
            }
        case .text(let value):
            TextInput("Text", text: value.$text)
        case .number(let value):
            TextInput("Number", text: value.$text)
        case .note(let value):
            TextEditor(text: value.$text).frame(minHeight: 50)
        case .attachment:
            if #available(iOS 16.0, *) {
                makeImportAttachmentButton()
            } else {
                Text("Not supported")
            }
        case .undefined:
            Text("Undefined")
        }
    }
    
    @available(iOS 16.0, *)
    @ViewBuilder
    private func makeImportAttachmentButton() -> some View {
        Button {
            attachmentActionSheetIsShown.toggle()
        } label: {
            Text(viewModel.isEmpty ? "Add attachment..." : viewModel.value)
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
            Button("Yes", action: viewModel.openSettingsApp)
            Button("No", action: {})
        }, message: {
            Text("You have not given permission to access the gallery. To be able to use this function, you must reactivate the permission in your settings. Please note that the app will restart after changing the authorization and your previous entries will be lost. Do you want to go to the settings?")
        })
    }
}
