import WebKit

@MainActor
final class URLResolver: NSObject, WKNavigationDelegate {
    private var continuation: CheckedContinuation<URL, Error>?
    private var isNavigationFinished = false
    private var provideLinkDelayTask: Task<Void, Never>?
    private var isCancelled: Bool = false
    private var urlObservation: NSKeyValueObservation?
    private let webView = WKWebView()

    private override init() {
        super.init()
        urlObservation = webView.observe(\.url, options: .new) { [weak self] _, change in
            MainActor.assumeIsolated {
                let link = change.newValue.flatMap { $0 }
                guard let self, !self.isCancelled, self.isNavigationFinished, let link = link else { return }
                self.provide(link)
            }
        }
        webView.navigationDelegate = self
    }

    static func resolve(_ link: URL) async throws -> URL {
        try await URLResolver().resolve(link)
    }

    private func resolve(_ link: URL) async throws -> URL {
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
