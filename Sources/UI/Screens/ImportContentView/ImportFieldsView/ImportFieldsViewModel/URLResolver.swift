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

    static func resolve(_ link: URL) -> AsyncStream<URL> {
        AsyncStream(URL.self, bufferingPolicy: .bufferingNewest(5)) { continuation in
            let resolver = URLResolver()
            resolver.onLinkProvided = {
                continuation.yield($0)
            }
            resolver.onFinish = continuation.finish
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
            log(JournalError.unexpected())
            return
        }
        isNavigationFinished = true
        provide(link)
    }

    private func provide(_ link: URL) {
        onLinkProvided?(link)
        guard isNavigationFinished else { return }
        provideLinkDelayTask?.cancel()
        provideLinkDelayTask = Task {
            do {
                try await Task.sleep(nanoseconds: 2 * NSEC_PER_SEC)
            } catch is CancellationError {
                return
            } catch {
                log(JournalError.unexpected(originalError: error))
            }
            onFinish?()
        }
    }
}
