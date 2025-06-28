import UIKit

final class TransformViewCoordinator: BaseModalCoordinator<[ActionLink.Transform]> {
    let screenFactory: ScreenFactory
    let transform: ActionLink.Transform?
    let transforms: [ActionLink.Transform]

    init(screenFactory: ScreenFactory, navigationController: UINavigationController, transform: ActionLink.Transform?, transforms: [ActionLink.Transform], onFinish: @escaping ([ActionLink.Transform]?) -> Void) {
        self.screenFactory = screenFactory
        self.transform = transform
        self.transforms = transforms
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let vc = screenFactory.makeTransformView(transform: transform, transforms: transforms, coordinator: self)
        super.start(vc: vc)
    }
}
