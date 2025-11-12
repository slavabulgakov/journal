import UIKit

final class TransformViewCoordinator: BaseModalCoordinator2<[ActionLink.Transform]> {
    let screenFactory: ScreenFactory
    let transform: ActionLink.Transform?
    let transforms: [ActionLink.Transform]

    init(screenFactory: ScreenFactory, viewController: UIViewController, transform: ActionLink.Transform?, transforms: [ActionLink.Transform], onFinish: @escaping ([ActionLink.Transform]?) -> Void) {
        self.screenFactory = screenFactory
        self.transform = transform
        self.transforms = transforms
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let viewModel = TransformViewModel(transform, transforms: transforms, coordinator: self)
        let view = TransformView(viewModel: viewModel)
        super.start(view: view)
    }
}
