import SwiftUI

@MainActor
final class NavigationState<D: Hashable>: ObservableObject {
    @Published var path = NavigationPath()

    func makeViewController<Content: View, DestinationView: View>(
        content: Content,
        @ViewBuilder destination: @escaping (D) -> DestinationView
    ) -> UIViewController {
        let navigationStackView = NavigationStackView(self, content: content, destination: destination)
        return UIHostingController(rootView: navigationStackView)
    }

    private struct NavigationStackView<Content: View, DestinationView: View>: View {
        @ObservedObject var navigationState: NavigationState
        var content: Content
        var destination: (D) -> DestinationView

        init(_ navigationState: NavigationState, content: Content, @ViewBuilder destination: @escaping (D) -> DestinationView) {
            self.navigationState = navigationState
            self.content = content
            self.destination = destination
        }

        var body: some View {
            NavigationStack(path: $navigationState.path) {
                content
                    .navigationDestination(for: D.self) { screen in
                        destination(screen)
                    }
            }
        }
    }

    func push(_ screen: D) {
        path.append(screen)
    }

    func reset(to screens: [D]) {
        path = .init(screens)
    }
}
