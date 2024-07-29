import UIKit

extension EditFieldViewModel {
    var isPasteButtonShown: Bool {
        switch kind {
        case .actionLink(let link):
            return isPasteButtonShown(for: link)
        case .attachment:
            return !shareContent.fileURLs.isEmpty || !shareContent.images.isEmpty
        case .text, .note:
            return !shareContent.text.isEmpty
        case .number, .unsupported:
            return false
        }
    }

    func paste() {
        switch kind {
        case .actionLink(let actionLinkValue):
            showDataExtractor(for: actionLinkValue)
        case .attachment:
            if !shareContent.fileURLs.isEmpty {
                addAttachmentIfNeeded(from: .success(.urls(shareContent.fileURLs)))
            } else if !shareContent.images.isEmpty {
                addAttachmentIfNeeded(from: .success(.images(shareContent.images)))
            }
        case .text(let valueViewMode), .note(let valueViewMode):
            valueViewMode.value = shareContent.text
        case .number, .unsupported:
            return
        }
    }
}
