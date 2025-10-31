import SwiftUI
import WebKit

struct WebView: View {
    @Binding var url: URL?
    @Binding var isLoading: Bool
    let onContentChange: (String) -> Void
    @StateObject private var viewModel = WebViewModel()

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                TextField("Search or enter website name", text: $viewModel.urlInputText)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .submitLabel(.go)
                    .onSubmit(viewModel.go)
                if !viewModel.urlInputText.isEmpty {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.urlInputText = ""
                        }
                    }, label: { Image(systemName: "xmark.circle.fill").resizable() })
                    .frame(width: 14, height: 14)
                    .buttonStyle(.plain)
                    .foregroundColor(.gray)
                }
                Button(action: viewModel.go, label: { Image(systemName: "arrow.right.circle") })
            }
            WebViewWrapper(url: $viewModel.url, isLoading: $isLoading, onContentChange: onContentChange)
        }
        .onAppear {
            viewModel.url = url
        }
        .onChange(of: viewModel.url) { url = $0 }
    }

    private struct WebViewWrapper: UIViewRepresentable {
        @Binding var url: URL?
        @Binding var isLoading: Bool
        let onContentChange: (String) -> Void

        func makeUIView(context: Context) -> WKWebView {
            let coordinator = context.coordinator
            let webView = WKWebView()
            webView.addObserver(coordinator, forKeyPath: #keyPath(WKWebView.url), options: .new, context: nil)
            webView.addObserver(coordinator, forKeyPath: #keyPath(WKWebView.isLoading), options: .new, context: nil)
            webView.navigationDelegate = coordinator
            return webView
        }

        func updateUIView(_ webView: WKWebView, context: Context) {
            if let url = url, webView.url != url {
                let request = URLRequest(url: url)
                webView.load(request)
            }
        }

        func makeCoordinator() -> WebViewCoordinator {
            WebViewCoordinator(onContentChange: onContentChange, onURLChange: { url in
                DispatchQueue.main.async {
                    self.url = url
                }
            }, onLoadingStateChange: { isLoading in
                DispatchQueue.main.async {
                    self.isLoading = isLoading
                }
            })
        }
    }
}

private final class WebViewCoordinator: NSObject, WKNavigationDelegate {
    private let onURLChange: (URL) -> Void
    private let onContentChange: (String) -> Void
    private let onLoadingStateChange: (Bool) -> Void

    init(onContentChange: @escaping (String) -> Void, onURLChange: @escaping (URL) -> Void, onLoadingStateChange: @escaping (Bool) -> Void) {
        self.onURLChange = onURLChange
        self.onContentChange = onContentChange
        self.onLoadingStateChange = onLoadingStateChange
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        guard let newValue = change?[.newKey] else { return }
        switch newValue {
        case let url as URL:
            log(log: "\(url)")
            MainActor.assumeIsolated {
                onURLChange(url)
            }
        case let isLoading as Bool:
            log(log: "\(isLoading)")
            MainActor.assumeIsolated {
                onLoadingStateChange(isLoading)
            }
        default:
            break
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        webView.evaluateJavaScript(
            "document.documentElement.outerHTML.toString()",
            completionHandler: { [weak self] html, error in
                if let error {
                    log(log: "\(error)", type: .error)
                }
                if let htmlContent = html as? String {
                    self?.onContentChange(htmlContent)
                } else {
                    log(log: "html variable should have String type", type: .error)
                }
            }
        )
    }
}
