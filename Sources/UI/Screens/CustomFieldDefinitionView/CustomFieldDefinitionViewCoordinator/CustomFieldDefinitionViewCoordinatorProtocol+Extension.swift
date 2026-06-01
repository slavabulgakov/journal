import UIKit

extension CustomFieldDefinitionViewCoordinatorProtocol {
    func show(_ action: CustomFieldDefinition.Action?, actions: [CustomFieldDefinition.Action], onFinish: @escaping ([CustomFieldDefinition.Action]) -> Void) {
        var coordinator: FieldActionViewCoordinator!
        coordinator = FieldActionViewCoordinator(action: action, actions: actions, viewController: viewController, onFinish: { [weak self] actions in
            if let actions {
                onFinish(actions)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void) {
        var coordinator: RegexViewCoordinator!
        coordinator = RegexViewCoordinator(regex: regex, regexes: regexes, viewController: viewController, onFinish: { [weak self] regexes in
            if let regexes {
                onChanged(regexes)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func dismissAndReturn(_ result: CustomFieldDefinition) {}

    func shareFile(_ url: URL) {
        let vc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        viewController.present(vc, animated: true)
    }

    func dismiss() {
        log(log: "The method `\(#function)` should be overridden.", type: .error)
    }
}
