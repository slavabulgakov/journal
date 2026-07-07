import SwiftUI

class EmptyRouteModalCoordinator<T>: BaseModalCoordinator<T, EmptyRoute> {
    func start(view: some View) {
        start(view: view, destination: { _ in })
    }
}

enum EmptyRoute: Hashable {}
