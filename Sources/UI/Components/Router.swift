import SwiftUI

@MainActor
final class Router: ObservableObject {
    @Published private var path = NavigationPath()

    func makeViewController<Content: View, DestinationView: View>(
        content: Content,
        @ViewBuilder destination: @escaping (Screen) -> DestinationView
    ) -> UIViewController {
        let navigationStackView = NavigationStackView(router: self, content: content, destination: destination)
        return UIHostingController(rootView: navigationStackView)
    }

    private struct NavigationStackView<Content: View, DestinationView: View>: View {
        @ObservedObject var router: Router
        var content: Content
        var destination: (Screen) -> DestinationView

        init(router: Router, content: Content, @ViewBuilder destination: @escaping (Screen) -> DestinationView) {
            self.router = router
            self.content = content
            self.destination = destination
        }

        var body: some View {
            NavigationStack(path: $router.path) {
                content
                    .navigationDestination(for: Screen.self) { screen in
                        destination(screen)
                    }
            }
        }
    }

    func push(_ screen: Screen) {
        path.append(screen)
    }

    func reset(to screens: [Screen]) {
        path = .init(screens)
    }
}
