import UIKit
import UniformTypeIdentifiers

enum ExternalContentItem {
    case image(image: UIImage, fileName: String?)
    case fileURL(URL)
    case text(String)
    case data(Data, fileName: String)

    init(_ type: UTType, object: NSSecureCoding, fileName: String?) throws(JournalError) {
        switch (type, object) {
        case (.image, let image as UIImage):
            self = .image(image: image, fileName: fileName)
        case (.text, let text as String):
            self = .text(text)
        case (.text, let url as URL):
            let text = try JournalError.wrap(String(contentsOf: url)) 
            self = .text(text)
        case (_, let url as URL):
            if url.isFileURL {
                self = .fileURL(url)
            } else {
                self = .text(url.absoluteString)
            }
        default:
            throw JournalError.unexpected()
        }
    }
}
