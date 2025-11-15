import SwiftUI

@MainActor
final class NavigationStackCoordinator: ObservableObject {
    @Published private var path = NavigationPath()

    func makeViewController<Content: View, DestinationView: View>(
        content: Content,
        @ViewBuilder destination: @escaping (Screen) -> DestinationView
    ) -> UIViewController {
        let navigationStackView = NavigationStackView(coordinator: self, content: content, destination: destination)
        return UIHostingController(rootView: navigationStackView)
    }

    private struct NavigationStackView<Content: View, DestinationView: View>: View {
        @ObservedObject var coordinator: NavigationStackCoordinator
        var content: Content
        var destination: (Screen) -> DestinationView

        init(coordinator: NavigationStackCoordinator, content: Content, @ViewBuilder destination: @escaping (Screen) -> DestinationView) {
            self.coordinator = coordinator
            self.content = content
            self.destination = destination
        }

        var body: some View {
            NavigationStack(path: $coordinator.path) {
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

    func reset(to screen: Screen) {
        path = .init([screen])
    }
}
