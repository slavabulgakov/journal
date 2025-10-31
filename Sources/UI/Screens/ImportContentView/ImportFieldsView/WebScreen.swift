import SwiftUI
import WebKit

struct WebScreen: View {
    var url: URL?
    var onDone: () -> Void

    var body: some View {
        NavigationView {
            WebViewWrapper(url: url)
                .toolbar(content: {
                    ToolbarItem(placement: .automatic) {
                        Button("Done", action: onDone)
                    }
                })
        }
    }

    private struct WebViewWrapper: UIViewRepresentable {
        var url: URL?

        func makeUIView(context: Context) -> WKWebView {
            WKWebView()
        }

        func updateUIView(_ webView: WKWebView, context: Context) {
            if let url = url {
                let request = URLRequest(url: url)
                webView.load(request)
            }
        }
    }
}
