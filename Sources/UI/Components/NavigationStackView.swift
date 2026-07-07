import SwiftUI

struct NavigationStackView<Content: View, DestinationView: View, D: Hashable>: View {
    @ObservedObject var navigationState: NavigationState<D>
    var content: Content
    var destination: (D) -> DestinationView

    init(_ navigationState: NavigationState<D>, content: Content, @ViewBuilder destination: @escaping (D) -> DestinationView) {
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

    static func makeViewController(
        _ navigationState: NavigationState<D>,
        content: Content,
        @ViewBuilder destination: @escaping (D) -> DestinationView
    ) -> UIViewController {
        let navigationStackView = NavigationStackView(navigationState, content: content, destination: destination)
        return UIHostingController(rootView: navigationStackView)
    }
}
