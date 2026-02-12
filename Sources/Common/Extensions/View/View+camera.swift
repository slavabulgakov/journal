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
            task(id: isPresented.wrappedValue) {
                if isPresented.wrappedValue {
                    isPresented.wrappedValue = false
                    completion(.failure(.expected(localizedDescription: "Camera not available")))
                }
            }
        }
    }
}
