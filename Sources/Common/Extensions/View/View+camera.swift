import SwiftUI

extension View {
    @ViewBuilder
    func camera(isPresented: Binding<Bool>, completion: @escaping (Result<AttachmentContent, JournalError>) -> Void) -> some View {
        fullScreenCover(
            isPresented: isPresented,
            content: { ImagePicker(completion: { result in
                completion(result)
            }).ignoresSafeArea(.all) }
        )
    }
}
