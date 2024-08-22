import UIKit

enum ExternalContentItem {
    case image(image: UIImage, fileName: String?)
    case fileURL(URL)
    case text(String)
    case data(Data, fileName: String)

    init?(_ type: ExternalContentType, object: NSSecureCoding, fileName: String?) {
        switch (type, object) {
        case (.image, let image as UIImage):
            self = .image(image: image, fileName: fileName)
        case (.text, let text as String):
            self = .text(text)
        case (.text, let url as URL):
            let text = try? String(contentsOf: url)
            assert(text != nil)
            self = .text(text ?? "")
        case (_, let url as URL):
            if url.isFileURL {
                self = .fileURL(url)
            } else {
                self = .text(url.absoluteString)
            }
        default:
            return nil
        }
    }
}
