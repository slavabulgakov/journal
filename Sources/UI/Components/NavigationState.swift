import SwiftUI

final class NavigationState<D: Hashable>: ObservableObject {
    @Published var path = [D]()

    func push(_ screen: D) {
        path.append(screen)
    }

    func reset(to screens: [D]) {
        path = .init(screens)
    }
}
