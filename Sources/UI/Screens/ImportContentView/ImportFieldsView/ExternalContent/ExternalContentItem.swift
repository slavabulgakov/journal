import UIKit
import UniformTypeIdentifiers

enum ExternalContentItem {
    case image(image: UIImage, fileName: String?)
    case fileURL(URL)
    case text(String)
    case fild(Data, fileName: String)
    case attachments([AttachmentContent])

    init(_ type: UTType, object: NSSecureCoding, fileName: String?) throws(JournalError) {
        switch (type, object) {
        case (.image, let image as UIImage):
            self = .image(image: image, fileName: fileName)
        case (.text, let text as String):
            self = .text(text)
        case (.text, let url as URL):
            let text = try JournalError.wrap(String(contentsOf: url)) 
            self = .text(text)
        case (.text, let data as Data):
            self = .text(try String(data: data, encoding: .utf8).unwrap())
        case (_, let url as URL):
            if url.isFileURL {
                self = .fileURL(url)
            } else {
                self = .text(url.absoluteString)
            }
        default:
            throw JournalError.unexpected(localizedDescription: "The app doesn't currently support this data type. We are working to support it.")
        }
    }
}
