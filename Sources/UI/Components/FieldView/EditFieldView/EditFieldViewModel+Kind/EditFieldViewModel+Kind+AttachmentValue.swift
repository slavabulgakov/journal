import Foundation

extension EditFieldViewModel.Kind {
    final class AttachmentValue: InputWrapperViewModel {
        @Published var value: Attachment?

        init(attachment: Attachment?) {
            self.value = attachment
        }
    }
}
