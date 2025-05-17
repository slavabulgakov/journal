import SwiftUI

struct ShareContentBrowser: View {
    let coordinator: ShareContenViewCoordinator
    @Binding var url: URL?
    @State private var isLoading: Bool = false
    @StateObject var viewModel: ViewModel

    init(_ url: Binding<URL?>, state: Published<ShareContentBrowserState?>, coordinator: ShareContenViewCoordinator) {
        _url = url
        _viewModel = StateObject(wrappedValue: ViewModel(state: state))
        self.coordinator = coordinator
    }

    var body: some View {
        WebView(url: $url, isLoading: $isLoading, onContentChange: { _ in })
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close", action: { coordinator.dismissBrowser(nil) })
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if viewModel.state == .waitingNewBrowserFields || isLoading {
                        ProgressView().progressViewStyle(.circular)
                    }
                }
            })
            .overlay {
                if viewModel.state == .finishing {
                    Text("Done!")
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                        .transition(.opacity)
                }
            }
            .animation(.default, value: viewModel.state)
    }

    final class ViewModel: ObservableObject {
        @Published var state: ShareContentBrowserState?

        init(state: Published<ShareContentBrowserState?>) {
            _state = state
        }
    }
}
