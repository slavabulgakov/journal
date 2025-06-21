import SwiftUI

struct ShareContentWebBrowser: View {
    let coordinator: ShareContenViewCoordinatorProtocol
    @Binding var url: URL?
    @StateObject var viewModel: ViewModel
    @State private var isLoading: Bool = false

    init(_ url: Binding<URL?>, state: Published<ShareContentWebBrowserState?>, coordinator: ShareContenViewCoordinatorProtocol) {
        _url = url
        _viewModel = StateObject(wrappedValue: ViewModel(state: state))
        self.coordinator = coordinator
    }

    var body: some View {
        WebView(url: $url, isLoading: $isLoading, onContentChange: { _ in })
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close", action: coordinator.dismissWebBrowser)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if viewModel.state == .waitingNewWebBrowserFields || isLoading {
                        ProgressView().progressViewStyle(.circular)
                    }
                }
            })
            .overlay {
                if viewModel.state == .finishing {
                    Rectangle()
                        .fill(Color.black.opacity(0.4))
                        .ignoresSafeArea()
                        .transition(.opacity)
                }
            }
            .overlay {
                if viewModel.state == .finishing {
                    Image(systemName: "checkmark")
                        .resizable()
                        .padding()
                        .frame(width: 70, height: 70)
                        .background(.regularMaterial)
                        .cornerRadius(8)
                        .transition(.opacity.combined(with: .scale(scale: 1.5)))
                }
            }
            .animation(.default, value: viewModel.state)
    }

    final class ViewModel: ObservableObject {
        @Published var state: ShareContentWebBrowserState?

        init(state: Published<ShareContentWebBrowserState?>) {
            _state = state
        }
    }
}
