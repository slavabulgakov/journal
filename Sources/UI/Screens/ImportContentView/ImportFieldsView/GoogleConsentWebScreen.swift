import SwiftUI
import WebKit

struct GoogleConsentWebScreen: View {
    var onDone: () -> Void
    @State private var isLoading = false

    var body: some View {
        NavigationView {
            VStack {
                Label("Scroll down to the bottom of the consent page, make your choice (tap Accept or Reject), and then tap the Done button in the top-right corner of the screen", systemImage: "info.circle")
                    .padding()
                WebViewWrapper(onLoadingStateChange: { isLoading = $0 })
                    .toolbar(content: {
                        ToolbarItem(placement: .automatic) {
                            Button("Done", action: onDone)
                        }
                        ToolbarItem(placement: .navigationBarLeading) {
                            if isLoading {
                                ProgressView().progressViewStyle(.circular)
                            }
                        }
                    })
            }
        }
    }

    private struct WebViewWrapper: UIViewRepresentable {
        var onLoadingStateChange: (Bool) -> Void

        func makeUIView(context: Context) -> WKWebView {
            let webView = WKWebView()
            webView.addObserver(context.coordinator, forKeyPath: #keyPath(WKWebView.isLoading), options: .new, context: nil)
            let request = URLRequest(url: URL(string: "https://www.google.com")!)
            webView.load(request)
            return webView
        }

        func updateUIView(_ webView: WKWebView, context: Context) {}

        func makeCoordinator() -> WebViewCoordinator {
            WebViewCoordinator(onLoadingStateChange: { isLoading in
                DispatchQueue.main.async {
                    self.onLoadingStateChange(isLoading)
                }
            })
        }
    }
}

@MainActor
private final class WebViewCoordinator: NSObject {
    private let onLoadingStateChange: (Bool) -> Void

    init(onLoadingStateChange: @escaping (Bool) -> Void) {
        self.onLoadingStateChange = onLoadingStateChange
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        guard let newValue = change?[.newKey] else { return }
        switch newValue {
        case let isLoading as Bool:
            MainActor.assumeIsolated {
                onLoadingStateChange(isLoading)
            }
        default:
            break
        }
    }
}
