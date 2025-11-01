import WebKit

@MainActor
final class URLResolver: NSObject, WKNavigationDelegate {
    private var continuation: CheckedContinuation<URL, Error>?
    private var isNavigationFinished = false
    private var provideLinkDelayTask: Task<Void, Never>?
    private var isCancelled: Bool = false
    private lazy var webView: WKWebView = {
        let webView = WKWebView()
        webView.navigationDelegate = self
        webView.addObserver(self, forKeyPath: #keyPath(WKWebView.url), options: .new, context: nil)
        return webView
    }()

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

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        guard let newValue = change?[.newKey] else { return }
        switch newValue {
        case let link as URL:
            MainActor.assumeIsolated {
                guard !isCancelled, isNavigationFinished else { return }
                provide(link)
            }
        default:
            break
        }
    }

    private func provide(_ link: URL) {
        provideLinkDelayTask?.cancel()
        provideLinkDelayTask = Task {
            do {
                try await Task.sleep(nanoseconds: 2 * NSEC_PER_SEC)
                continuation?.resume(returning: link)
            } catch is CancellationError {
            } catch {
                log(JournalError.unexpected(originalError: error))
            }
        }
    }
}
