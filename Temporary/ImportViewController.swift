import UIKit
import WebKit

final class ImportViewController: UIViewController {
    let webView = WKWebView(frame: .zero)
    let string: String
    var observation: NSKeyValueObservation?

    init(string: String) {
        self.string = string
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
//        webView.navigationDelegate = self
        observation = webView.observe(\.url, options: .new) { wv, change in
            log(log: "url: \(wv.url?.absoluteString)")
        }
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        webView.load(URLRequest(url: URL(string: string)!))
        
        let button = UIButton(type: .system)
        button.setTitle("refresh", for: .normal)
        button.addTarget(self, action: #selector(refresh), for: .touchUpInside)
        button.frame = CGRect(x: 100, y: 100, width: 100, height: 44)
        view.addSubview(button)
    }
    
    @objc func refresh() {
        log(log: "url: \(webView.url?.absoluteString)")
    }
}

//extension ImportViewController: WKNavigationDelegate {
//    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
//        log(log: "url: \(webView.url?.absoluteString)")
//        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
//            log(log: "url2: \(webView.url?.absoluteString)")
//        }
//    }
//
//    func webView(_ webView: WKWebView, didReceiveServerRedirectForProvisionalNavigation navigation: WKNavigation!) {
//        log(log: "url: \(webView.url?.absoluteString)")
//    }
//
//    func webView(_ webView: WKWebView,
//                 decidePolicyFor navigationAction: WKNavigationAction,
//                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
//        log(log: "url: \(webView.url?.absoluteString)")
//        decisionHandler(.allow)
//    }
//}
