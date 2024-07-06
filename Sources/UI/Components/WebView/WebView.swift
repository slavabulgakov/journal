import SwiftUI
import WebKit

struct WebView: View {
    @Binding var url: URL?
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
            WebViewWrapper(viewModel: viewModel)
        }
        .onAppear { viewModel.url = url }
        .onChange(of: viewModel.url) { url = $0 }
    }

    @MainActor
    private struct WebViewWrapper: UIViewRepresentable {
        @ObservedObject var viewModel: WebViewModel

        func makeUIView(context: Context) -> WKWebView {
            let webView = WKWebView()
            webView.addObserver(viewModel.webViewDelegate, forKeyPath: #keyPath(WKWebView.url), options: .new, context: nil)
            return webView
        }

        func updateUIView(_ webView: WKWebView, context: Context) {
            if let url = viewModel.url, webView.url != url {
                let request = URLRequest(url: url)
                webView.load(request)
            }
        }
    }
}

final class WebViewDelegate: NSObject {
    var onURLChange: (URL) -> Void = { _ in }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if let newValue = change?[.newKey] as? URL {
            print(newValue)
            onURLChange(newValue)
        }
    }
}
