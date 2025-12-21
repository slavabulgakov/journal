import WebKit

@MainActor
final class URLResolver: NSObject, WKNavigationDelegate {
    private var isNavigationFinished = false
    private var provideLinkDelayTask: Task<Void, Never>?
    private var isCancelled: Bool = false
    private var urlObservation: NSKeyValueObservation?
    private let webView = WKWebView()
    private var onLinkProvided: ((URL) -> Void)?
    private var onFinish: (() -> Void)?
    private var onFailure: ((JournalError) -> Void)?

    private override init() {
        super.init()
        urlObservation = webView.observe(\.url, options: .new) { [weak self] _, change in
            MainActor.assumeIsolated {
                let link = change.newValue.flatMap { $0 }
                guard let self, !self.isCancelled, let link = link else { return }
                self.provide(link)
            }
        }
        webView.navigationDelegate = self
    }

    static func resolve(_ link: URL) -> AsyncThrowingStream<URL, Error> {
        AsyncThrowingStream(URL.self, bufferingPolicy: .bufferingNewest(5)) { continuation in
            let resolver = URLResolver()
            resolver.onLinkProvided = {
                continuation.yield($0)
            }
            resolver.onFinish = {
                continuation.finish()
            }
            resolver.onFailure = { error in
                continuation.finish(throwing: error)
            }
            continuation.onTermination = { _ in
                Task { @MainActor in
                    resolver.stop()
                }
            }
            resolver.start(link)
        }
    }

    private func start(_ link: URL) {
        webView.load(URLRequest(url: link))
    }

    private func stop() {
        isCancelled = true
        webView.stopLoading()
        provideLinkDelayTask?.cancel()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard !isCancelled else { return }
        guard let link = webView.url else {
            onFailure?(JournalError.unexpected())
            return
        }
        isNavigationFinished = true
        provide(link)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
        onFailure?(.unexpected(localizedDescription: error.localizedDescription, originalError: error))
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
        onFailure?(.unexpected(localizedDescription: error.localizedDescription, originalError: error))
    }

    private func provide(_ link: URL) {
        log(log: link.absoluteString, type: .debug)
        provideLinkDelayTask?.cancel()
        onLinkProvided?(link)
        guard isNavigationFinished else { return }
        provideLinkDelayTask = Task {
            do {
                try await Task.sleep(nanoseconds: 2 * NSEC_PER_SEC)
            } catch is CancellationError {
                return
            } catch {
                onFailure?(JournalError.unexpected(originalError: error))
            }
            onFinish?()
        }
    }
}
