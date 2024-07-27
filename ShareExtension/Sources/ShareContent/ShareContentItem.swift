import UIKit

enum ShareContentItem {
    enum UTI: String, CaseIterable {
        case text = "public.text"
        case url = "public.url"
        case image = "public.image"
        case movie = "public.movie"
    }

    case url(URL)
    case text(String)
    case image(data: Data, url: URL?)
    case video(URL)
    case data(data: Data, url: URL)

    init?(_ key: UTI, object: NSSecureCoding) {
        switch key {
        case .image:
            if let image = object as? UIImage, let data = image.jpegData(compressionQuality: 1) {
                self = .image(data: data, url: nil)
            } else if let url = object as? URL,
                      let image = UIImage(contentsOfFile: url.path),
                      let data = image.jpegData(compressionQuality: 1) {
                self = .image(data: data, url: url)
            } else if let data = object as? Data {
                self = .image(data: data, url: nil)
            } else {
                return nil
            }
        case .movie:
            if let url = object as? URL {
                self = .video(url)
            } else {
                return nil
            }
        case .text:
            if let text = object as? String {
                self = .text(text)
            } else if let url = object as? URL,
                      let data = try? Data(contentsOf: url),
                      let text = String(data: data, encoding: .utf8) {
                self = .text(text)
            } else {
                return nil
            }
        case .url:
            guard let url = object as? URL else {
                return nil
            }
            if url.isFileURL, let data = try? Data(contentsOf: url) {
                self = .data(data: data, url: url)
            } else {
                self = .url(url)
            }
        }
    }
}
