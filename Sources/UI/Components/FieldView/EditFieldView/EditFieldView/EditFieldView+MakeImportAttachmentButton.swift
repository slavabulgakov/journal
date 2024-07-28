import SwiftUI

extension EditFieldView {
    @ViewBuilder
    func makeImportAttachmentButton(value: Binding<Attachment?>) -> some View {
        if #available(iOS 16.0, *) {
            makeButton(value: value)
        } else {
            Text("Not supported")
        }
    }

    @available(iOS 16.0, *)
    @ViewBuilder
    private func makeButton(value: Binding<Attachment?>) -> some View {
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
        .alert("The gallery access required.", isPresented: $settingsAlertIsShown, actions: {
            Button("Yes", action: { viewModel.openSettingsApp() })
            Button("No", role: .cancel, action: {})
        }, message: {
            Text("You have not given permission to access the gallery. To be able to use this function, you must reactivate the permission in your settings. Please note that the app will restart after changing the authorization and your previous entries will be lost. Do you want to go to the settings?")
        })
    }
}
