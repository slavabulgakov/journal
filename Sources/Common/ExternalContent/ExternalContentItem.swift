import UIKit

struct ExternalContentItem {
    let text: String?
    let fileURL: URL?
    let image: UIImage?

    init(_ key: ExternalContentType, object: NSSecureCoding) {
        var text: String? = nil
        var fileURL: URL? = nil
        var image: UIImage? = nil
        switch key {
        case .image:
            image = object as? UIImage
            fileURL = object as? URL
        case .movie:
            fileURL = object as? URL
        case .text:
            text = (object as? String) ?? (object as? URL).flatMap({ try? String(contentsOf: $0) })
        case .url:
            let url = object as? URL
            fileURL = url?.isFileURL == true ? url : nil
            text = url?.isFileURL == false ? url?.absoluteString : nil
        case .fileURL:
            fileURL = object as? URL
        }
        self.text = text
        self.fileURL = fileURL
        self.image = image
    }
}
