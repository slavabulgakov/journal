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
                makeButton(attachment: viewModel.value).alert(error: $viewModel.error) {}
            } else {
                Text("Not supported")
            }
        }

        @ViewBuilder
        private func makeButton(attachment: Attachment?) -> some View {
            Button {
                attachmentActionSheetIsShown.toggle()
            } label: {
                if let attachment {
                    Text(attachment.fileName)
                } else {
                    Text("Add attachment...")
                }
            }.confirmationDialog("Add attachment", isPresented: $attachmentActionSheetIsShown) {
                Button("Choose file...") {
                    filePickerIsShown.toggle()
                }
                Button("Choose photo...") {
                    Task {
                        if await requestGalleryAuthorizationIfNeeded() {
                            photoPickerIsShown.toggle()
                        } else {
                            settingsAlertIsShown.toggle()
                        }
                    }
                }
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button("Take photo...") {
                        cameraIsShown.toggle()
                    }
                }
            }
            .fileImporter(isPresented: $filePickerIsShown, allowedContentTypes: [.item], allowsMultipleSelection: false, onCompletion: viewModel.addAttachment)
            .photosPicker(isPresented: $photoPickerIsShown, onCompletion: viewModel.addAttachment)
            .galleryAccessAlert(isPresented: $settingsAlertIsShown)
            .camera(isPresented: $cameraIsShown, completion: viewModel.addAttachment)
        }
    }
}
