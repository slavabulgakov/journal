import Foundation

final class ActionLinksGalleryViewModel: BaseViewModel {
    lazy var actionLinks: [URL] = {
        run { () throws(JournalError) in
            let source = try Bundle.main.url(forResource: "ActionLinksGallery", withExtension: nil).unwrap()
            let enumerator = try FileManager.default.enumerator(at: source, includingPropertiesForKeys: nil).unwrap()
            var urls = [URL]()
            for case let url as URL in enumerator where url.pathExtension == "fild" {
                urls.append(url)
            }
            return urls
        } ?? []
    }()
}
