import UIKit

enum ShareContentItem {
    enum UTI: String, CaseIterable {
        case text = "public.text"
        case url = "public.url"
        case image = "public.image"
        case movie = "public.movie"
    }

    case url(URL)
    case file(URL)
    case text(String)
    case image(UIImage)

    init?(_ key: UTI, object: NSSecureCoding) {
        switch key {
        case .image:
            if let image = object as? UIImage {
                self = .image(image)
            } else if let url = object as? URL {
                self = .file(url)
            } else {
                return nil
            }
        case .movie:
            if let url = object as? URL {
                self = .file(url)
            } else {
                return nil
            }
        case .text:
            if let text = object as? String {
                self = .text(text)
            } else if let url = object as? URL {
                self = .file(url)
            } else {
                return nil
            }
        case .url:
            guard let url = object as? URL else {
                return nil
            }
            if url.isFileURL {
                self = .file(url)
            } else {
                self = .url(url)
            }
        }
    }
}
