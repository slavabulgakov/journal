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
    let webViewDelegate = WebViewDelegate()

    init() {
        webViewDelegate.onURLChange = { [weak self] newURL in
            // this is workaround for the warning - `Publishing changes from within view updates is not allowed, this will cause undefined behavior`
            DispatchQueue.main.async {
                self?.url = newURL
            }
        }
    }

    func go() {
        url = URL(string: urlInputText)
    }
}
