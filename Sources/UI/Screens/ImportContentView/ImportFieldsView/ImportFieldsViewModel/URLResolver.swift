import WebKit

@MainActor
final class URLResolver: NSObject, WKNavigationDelegate {
    private var continuation: CheckedContinuation<URL, Error>?
    private var isNavigationFinished = false
    private var provideLinkDelayTask: Task<Void, Never>?
    private var isCancelled: Bool = false
    private let webViewObserver = WebViewObserver()
    private let webView = WKWebView()

    override init() {
        webView.addObserver(webViewObserver, forKeyPath: #keyPath(WKWebView.url), options: .new, context: nil)
        super.init()
        webView.navigationDelegate = self
        webViewObserver.onLinkChange = { [weak self] link in
            guard let self, !isCancelled, isNavigationFinished else { return }
            provide(link)
        }
    }

    deinit {
        Task { @MainActor [webViewObserver, webView] in
            webView.removeObserver(webViewObserver, forKeyPath: #keyPath(WKWebView.url))
        }
    }

    func resolve(_ link: URL) async throws -> URL {
        webView.load(URLRequest(url: link))
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                self.continuation = continuation
            }
        } onCancel: {
            MainActor.assumeIsolated {
                isCancelled = true
                webView.stopLoading()
                provideLinkDelayTask?.cancel()
                continuation?.resume(throwing: CancellationError())
            }
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard !isCancelled else { return }
        guard let link = webView.url else {
            continuation?.resume(throwing: JournalError.unexpected())
            return
        }
        isNavigationFinished = true
        provide(link)
    }

    private func provide(_ link: URL) {
        provideLinkDelayTask?.cancel()
        provideLinkDelayTask = Task {
            do {
                try await Task.sleep(nanoseconds: 2 * NSEC_PER_SEC)
                continuation?.resume(returning: link)
                continuation = nil
            } catch is CancellationError {
            } catch {
                log(JournalError.unexpected(originalError: error))
            }
        }
    }
}

@MainActor
private class WebViewObserver: NSObject {
    var onLinkChange: ((URL) -> Void)?

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        guard let newValue = change?[.newKey] else { return }
        switch newValue {
        case let link as URL:
            MainActor.assumeIsolated {
                onLinkChange?(link)
            }
        default:
            break
        }
    }
}
