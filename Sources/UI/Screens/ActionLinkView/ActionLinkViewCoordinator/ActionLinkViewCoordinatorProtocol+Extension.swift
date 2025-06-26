import UIKit

extension ActionLinkViewCoordinatorProtocol {
    func show(_ scheme: ActionLink.Scheme?, schemes: [String: ActionLink.Scheme], onFinish: @escaping ([String: ActionLink.Scheme]) -> Void) {
        var coordinator: SchemeViewCoordinator!
        coordinator = SchemeViewCoordinator(scheme: scheme, schemes: schemes, screenFactory: screenFactory, navigationController: navigationController, onFinish: { [weak self] schemes in
            if let schemes {
                onFinish(schemes)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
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
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showTransformationsView(
        variablesTransformations: [ActionLink.VariableTransformations],
        onVariablesTransformationsChange: @escaping ([ActionLink.VariableTransformations]) -> Void
    ) {
        let vc = screenFactory.makeTransformationsView(
            variablesTransformations: variablesTransformations,
            coordinator: self,
            onVariablesTransformationsChange: onVariablesTransformationsChange
        )
        navigationController.pushViewController(vc)
    }

    func dismissAndReturn(_ result: ActionLink) {}

    func showTransformationView(
        transformation: ActionLink.Transformation?,
        transformations: [ActionLink.Transformation],
        onFinish: @escaping ([ActionLink.Transformation]) -> Void
    ) {
        var coordinator: TransformationViewCoordinator!
        coordinator = TransformationViewCoordinator(screenFactory: screenFactory, navigationController: navigationController, transformation: transformation, transformations: transformations, onFinish: { [weak self] transformations in
            if let transformations {
                onFinish(transformations)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func shareFile(_ url: URL) {
        let vc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        navigationController.present(vc, animated: true)
    }
}
