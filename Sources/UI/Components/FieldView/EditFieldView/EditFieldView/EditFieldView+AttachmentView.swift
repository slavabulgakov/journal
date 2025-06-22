import SwiftUI

extension EditFieldView {
    struct AttachmentView: View {
        @ObservedObject var viewModel: EditFieldViewModel.Kind.AttachmentViewModel
        @State private var filePickerIsShown = false
        @State private var attachmentActionSheetIsShown = false
        @State private var photoPickerIsShown = false
        @State private var settingsAlertIsShown = false
        @State private var cameraIsShown = false

        var body: some View {
            if #available(iOS 16.0, *) {
                makeButton(attachment: viewModel.value).errorAlert(error: $viewModel.error)
            } else {
                Text("Not supported")
            }
        }

        @available(iOS 16.0, *)
        @ViewBuilder
        private func makeButton(attachment: Attachment?) -> some View {
            Button {
                attachmentActionSheetIsShown.toggle()
            } label: {
                Text(attachment?.fileName ?? "Add attachment...")
            }.confirmationDialog("Add attachment", isPresented: $attachmentActionSheetIsShown) {
                Button("File...") {
                    filePickerIsShown.toggle()
                }
                Button("Photo...") {
                    Task {
                        if await viewModel.requestGalleryAuthorizationIfNeeded() {
                            photoPickerIsShown.toggle()
                        } else {
                            settingsAlertIsShown.toggle()
                        }
                    }
                }
                Button("Camera...") {
                    cameraIsShown.toggle()
                }
            }
            .fileImporter(isPresented: $filePickerIsShown, allowedContentTypes: [.item], allowsMultipleSelection: false, onCompletion: viewModel.addAttachment)
            .photosPicker(isPresented: $photoPickerIsShown, onCompletion: viewModel.addAttachment)
            .fullScreenCover(isPresented: $cameraIsShown, content: { ImagePicker(completion: viewModel.addAttachment).ignoresSafeArea(.all) })
            .alert("The gallery access required.", isPresented: $settingsAlertIsShown, actions: {
                Button("Yes", action: viewModel.openSettingsApp)
                Button("No", role: .cancel, action: {})
            }, message: {
                Text("You have not given permission to access the gallery. To be able to use this function, you must reactivate the permission in your settings. Please note that the app will restart after changing the authorization and your previous entries will be lost. Do you want to go to the settings?")
            })
        }
    }
}
