import UIKit

extension EditFieldViewModel {
    var isPasteButtonShown: Bool {
        switch kind {
        case .actionLink(let link):
            return isPasteButtonShown(for: link)
        case .attachment:
            return UIPasteboard.general.hasImages
        case .text, .note:
            return UIPasteboard.general.hasStrings
        case .number, .unsupported:
            return false
        }
    }

    func paste() {
        switch kind {
        case .actionLink(let actionLinkValue):
            showDataExtractor(for: actionLinkValue)
        case .attachment:
            if let images = UIPasteboard.general.images {
                addAttachmentIfNeeded(from: .success(.images(images)))
            }
        case .text(let valueViewMode), .note(let valueViewMode):
            valueViewMode.value = UIPasteboard.general.strings?.joined(separator: "\n") ?? ""
        case .number, .unsupported:
            return
        }
    }

    @MainActor
    func openSettingsApp() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(settingsUrl)
    }
}
