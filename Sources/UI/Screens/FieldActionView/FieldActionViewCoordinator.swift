import UIKit

final class FieldActionViewCoordinator: EmptyRouteModalCoordinator<[CustomFieldDefinition.Action]> {
    let action: CustomFieldDefinition.Action?
    let actions: [CustomFieldDefinition.Action]

    init(action: CustomFieldDefinition.Action?, actions: [CustomFieldDefinition.Action], viewController: UIViewController, onFinish: @escaping ([CustomFieldDefinition.Action]?) -> Void) {
        self.action = action
        self.actions = actions
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let actionViewModel = FieldActionViewModel(action, actions: actions, coordinator: self)
        let view = FieldActionView(viewModel: actionViewModel)
        super.start(view: view)
    }
}
