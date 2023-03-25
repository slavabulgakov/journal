import UIKit
import WebKit

final class ImportViewController: UIViewController {
    let webView = WKWebView(frame: .zero)
    let string: String

    init(string: String) {
        self.string = string
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        webView.load(URLRequest(url: URL(string: string)!))
    }
}

extension ImportViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        print("url: \(webView.url?.absoluteString)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            print("url2: \(webView.url?.absoluteString)")
        }
    }
}
