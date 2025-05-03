import UIKit

final class TransformationViewCoordinator: BaseModalCoordinator<[ActionLink.Transformation]> {
    let screenFactory: ScreenFactory
    let transformation: ActionLink.Transformation?
    let transformations: [ActionLink.Transformation]

    init(screenFactory: ScreenFactory, navigationController: UINavigationController, transformation: ActionLink.Transformation?, transformations: [ActionLink.Transformation], onFinish: @escaping ([ActionLink.Transformation]?) -> Void) {
        self.screenFactory = screenFactory
        self.transformation = transformation
        self.transformations = transformations
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let vc = screenFactory.makeTransformationView(transformation: transformation, transformations: transformations, coordinator: self)
        super.start(vc: vc)
    }
}
