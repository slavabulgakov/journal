import SwiftUI

class BaseModalCoordinator<T>: RouteBaseModalCoordinator<T, EmptyRoute> {
    func start(view: some View) {
        start(view: view, destination: { _ in })
    }
}

enum EmptyRoute: Hashable {}
