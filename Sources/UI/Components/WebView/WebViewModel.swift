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

    func go() {
        if let url = URL(string: urlInputText), url.isValid {
            self.url = url
        } else {
            url = URL(string: "http://www.google.com/search?q=\(urlInputText)")
        }
    }
}
