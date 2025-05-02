import UIKit

@MainActor
protocol ActionLinkViewCoordinatorProtocol {
    var navigationController: UINavigationController { get }
    var screenFactory: ScreenFactory { get }
    func show(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], onFinish: @escaping ([ActionLink.Scheme]) -> Void)
    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void)
    func showTransformationsView(
        variablesTransformations: [ActionLink.VariableTransformations],
        onVariablesTransformationsChange: @escaping ([ActionLink.VariableTransformations]) -> Void
    )
    func dismissAndReturn(_ result: ActionLink)
    func dismiss()
}

extension ActionLinkViewCoordinatorProtocol {
    func show(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], onFinish: @escaping ([ActionLink.Scheme]) -> Void) {
        navigationController.presentViewController(screenFactory.makeSchemeView(scheme, schemes: schemes, onFinish: onFinish))
    }

    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void) {
        navigationController.presentViewController(screenFactory.makeRegexView(regex: regex, regexes: regexes, onChanged: onChanged))
    }

    func showTransformationsView(
        variablesTransformations: [ActionLink.VariableTransformations],
        onVariablesTransformationsChange: @escaping ([ActionLink.VariableTransformations]) -> Void
    ) {
        let vc = screenFactory.makeTransformationsView(
            variablesTransformations: variablesTransformations,
            onVariablesTransformationsChange: onVariablesTransformationsChange
        )
        navigationController.pushViewController(vc, animated: true)
    }

    func dismissAndReturn(_ result: ActionLink) {}
}

extension RootCoordinator: ActionLinkViewCoordinatorProtocol {}
