import UIKit

extension ActionLinkViewCoordinatorProtocol {
    func show(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], onFinish: @escaping ([ActionLink.Scheme]) -> Void) {
        var coordinator: SchemeViewCoordinator!
        coordinator = SchemeViewCoordinator(scheme: scheme, schemes: schemes, screenFactory: screenFactory, navigationController: navigationController, onFinish: { [weak self] schemes in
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
        coordinator = RegexViewCoordinator(regex: regex, regexes: regexes, screenFactory: screenFactory, navigationController: navigationController, onFinish: { [weak self] regexes in
            if let regexes {
                onChanged(regexes)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showTransformConfigView(
        transformConfig: [String: ActionLink.VariableTransforms],
        onTransformConfigChange: @escaping ([String: ActionLink.VariableTransforms]) -> Void
    ) {
        let vc = screenFactory.makeTransformConfigView(
            transformConfig: transformConfig,
            coordinator: self,
            onTransformConfigChange: onTransformConfigChange
        )
        navigationController.pushViewController(vc)
    }

    func dismissAndReturn(_ result: ActionLink) {}

    func showTransformView(
        transform: ActionLink.Transform?,
        transforms: [ActionLink.Transform],
        onFinish: @escaping ([ActionLink.Transform]) -> Void
    ) {
        var coordinator: TransformViewCoordinator!
        coordinator = TransformViewCoordinator(screenFactory: screenFactory, navigationController: navigationController, transform: transform, transforms: transforms, onFinish: { [weak self] transforms in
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
        navigationController.present(vc, animated: true)
    }

    func dismiss() {
        log(log: "The method `\(#function)` should be overridden.", type: .error)
    }
}
