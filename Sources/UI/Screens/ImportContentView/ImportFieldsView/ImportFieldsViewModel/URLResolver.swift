import WebKit

@MainActor
final class URLResolver: NSObject, WKNavigationDelegate {
    private var continuation: CheckedContinuation<URL, Error>?
    private var isNavigationFinished = false
    private var task: Task<Void, Never>?
    private var isCancelled: Bool = false
    private lazy var webView: WKWebView = {
        let webView = WKWebView()
        webView.navigationDelegate = self
        webView.addObserver(self, forKeyPath: #keyPath(WKWebView.url), options: .new, context: nil)
        return webView
    }()

    func resolve(_ url: URL) async throws -> URL {
        webView.load(URLRequest(url: url))
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                self.continuation = continuation
            }
        } onCancel: {
            MainActor.assumeIsolated {
                isCancelled = true
                webView.stopLoading()
                task?.cancel()
                continuation?.resume(throwing: CancellationError())
            }
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard !isCancelled else { return }
        guard let url = webView.url else {
            continuation?.resume(throwing: JournalError.unexpected())
            return
        }
        isNavigationFinished = true
        provide(url: url)
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        guard let newValue = change?[.newKey] else { return }
        switch newValue {
        case let url as URL:
            MainActor.assumeIsolated {
                guard !isCancelled, isNavigationFinished else { return }
                provide(url: url)
            }
        default:
            break
        }
    }

    private func provide(url: URL) {
        task?.cancel()
        task = Task {
            do {
                try await Task.sleep(nanoseconds: 2 * NSEC_PER_SEC)
                self.continuation?.resume(returning: url)
            } catch {}
        }
    }
}
