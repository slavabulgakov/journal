import Foundation
import SwiftUI

@MainActor
final class WebViewModel: ObservableObject {
    @Published var url: URL? {
        didSet {
            urlInputText = url?.absoluteString ?? ""
        }
    }
    @Published var urlInputText = ""
    var onContentChange: (String) -> Void = { _ in }
    let webViewDelegate = WebViewDelegate()

    init() {
        webViewDelegate.onURLChange = { [weak self] newURL in
            // this is workaround for the warning - `Publishing changes from within view updates is not allowed, this will cause undefined behavior`
            DispatchQueue.main.async {
                self?.url = newURL
            }
        }
        webViewDelegate.onContentChange = { [weak self] content in
            self?.onContentChange(content)
        }
    }

    func go() {
        if let url = URL(string: urlInputText), UIApplication.shared.canOpenURL(url) {
            self.url = url
        } else {
            url = URL(string: "http://www.google.com/search?q=\(urlInputText)")
        }
    }
}
