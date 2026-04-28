import UIKit

extension CustomFieldDefinitionViewCoordinatorProtocol {
    func show(_ scheme: CustomFieldDefinition.Scheme?, schemes: [CustomFieldDefinition.Scheme], onFinish: @escaping ([CustomFieldDefinition.Scheme]) -> Void) {
        var coordinator: SchemeViewCoordinator!
        coordinator = SchemeViewCoordinator(scheme: scheme, schemes: schemes, viewController: viewController, onFinish: { [weak self] schemes in
            if let schemes {
                onFinish(schemes)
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

    func showTransformConfigView() {
        router.push(.transformConfigView)
    }

    func dismissAndReturn(_ result: CustomFieldDefinition) {}

    func showTransformView(
        transform: CustomFieldDefinition.Transform?,
        transforms: [CustomFieldDefinition.Transform],
        onFinish: @escaping ([CustomFieldDefinition.Transform]) -> Void
    ) {
        var coordinator: TransformViewCoordinator!
        coordinator = TransformViewCoordinator(viewController: viewController, transform: transform, transforms: transforms, onFinish: { [weak self] transforms in
            if let transforms {
                onFinish(transforms)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func shareFile(_ url: URL) {
        let vc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        viewController.present(vc, animated: true)
    }

    func dismiss() {
        log(log: "The method `\(#function)` should be overridden.", type: .error)
    }
}
