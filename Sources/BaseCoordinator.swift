@MainActor
class BaseCoordinator {
    let presenter: Presenter
    let screenFactory: ScreenFactory

    init(presenter: Presenter, screenFactory: ScreenFactory) {
        self.presenter = presenter
        self.screenFactory = screenFactory
    }
}
