import UIKit

protocol ShareContent: Sendable {
    var text: String { get }
    var fileURLs: [URL] { get }
    var images: [UIImage] { get }
    
    @MainActor
    func load(_ extensionContext: NSExtensionContext?, onLoaded: @escaping @MainActor () -> Void)
    func stopLoading()
}

final class EmptyShareContent: ShareContent {
    let text = ""
    let fileURLs = [URL]()
    let images = [UIImage]()

    func load(_ extensionContext: NSExtensionContext?, onLoaded: @escaping @MainActor () -> Void) {
    }
    
    func stopLoading() {
    }
}
