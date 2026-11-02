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
                            Button("Done", systemImage: "checkmark", action: onDone)
                                .buttonStyle(.borderedProminent)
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
        var onLoadingStateChange: @MainActor (Bool) -> Void

        func makeUIView(context: Context) -> WKWebView {
            let webView = WKWebView()
            context.coordinator.isLoadingObservation = webView.observe(\.isLoading, options: .new) { _, change in
                MainActor.assumeIsolated {
                    guard let isLoading = change.newValue else { return }
                    onLoadingStateChange(isLoading)
                }
            }
            let request = URLRequest(url: URL(string: "https://www.google.com")!)
            webView.load(request)
            return webView
        }

        func updateUIView(_ webView: WKWebView, context: Context) {}

        func makeCoordinator() -> Coordinator {
            Coordinator()
        }
    }

    @MainActor
    private final class Coordinator: NSObject {
        var isLoadingObservation: NSKeyValueObservation?
    }
}
