import SwiftUI

extension View {
    @ViewBuilder
    func camera(isPresented: Binding<Bool>, completion: @escaping (Result<AttachmentContent, JournalError>) -> Void) -> some View {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            fullScreenCover(
                isPresented: isPresented,
                content: {
                    ImagePicker(completion: { result in
                        completion(result)
                    })
                    .ignoresSafeArea(.all)
                }
            )
        } else {
            alert("Camera not available", isPresented: isPresented) {
                Button("Close", action: {})
            }
        }
    }
}
