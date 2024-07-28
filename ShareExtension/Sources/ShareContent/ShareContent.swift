import UIKit

protocol ShareContent {
    var text: String { get }
    var fileURLs: [URL] { get }
    var images: [UIImage] { get }
    
    @MainActor
    func load(_ extensionContext: NSExtensionContext?, onLoaded: @escaping @MainActor () -> Void)
    func stopLoading()
}
