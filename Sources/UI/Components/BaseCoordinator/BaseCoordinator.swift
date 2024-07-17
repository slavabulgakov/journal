@MainActor
class BaseCoordinator {
    let presenter: Presenter
    let screenFactory: ScreenFactory

    init(_ presenter: Presenter, screenFactory: ScreenFactory) {
        self.presenter = presenter
        self.screenFactory = screenFactory
    }
}
