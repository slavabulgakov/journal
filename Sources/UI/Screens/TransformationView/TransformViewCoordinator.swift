import UIKit

final class TransformViewCoordinator: BaseModalCoordinator<[CustomFieldDefinition.Transform]> {
    let transform: CustomFieldDefinition.Transform?
    let transforms: [CustomFieldDefinition.Transform]

    init(viewController: UIViewController, transform: CustomFieldDefinition.Transform?, transforms: [CustomFieldDefinition.Transform], onFinish: @escaping ([CustomFieldDefinition.Transform]?) -> Void) {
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
