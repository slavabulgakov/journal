import UIKit

final class ActionLinkViewCoordinator: BaseModalCoordinator<ActionLink>, ActionLinkViewCoordinatorProtocol {
    let screenFactory: ScreenFactory
    var childCoordinators = [AnyObject]()

    init(screenFactory: ScreenFactory, navigationController: UINavigationController, onFinish: @escaping (ActionLink?) -> Void) {
        self.screenFactory = screenFactory
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let vc = screenFactory.makeActionLinkView(nil, isEditMode: false, coordinator: self)
        super.start(vc: vc)
    }
}
