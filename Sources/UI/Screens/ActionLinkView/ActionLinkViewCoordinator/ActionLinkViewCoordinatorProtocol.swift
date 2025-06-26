import UIKit

@MainActor
protocol ActionLinkViewCoordinatorProtocol: AnyObject, TransformationsViewCoordinator {
    var navigationController: UINavigationController { get }
    var screenFactory: ScreenFactory { get }
    var childCoordinators: [AnyObject] { get set }
    func show(_ scheme: ActionLink.Scheme?, schemes: [String: ActionLink.Scheme], onFinish: @escaping ([String: ActionLink.Scheme]) -> Void)
    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void)
    func showTransformationsView(
        variablesTransformations: [ActionLink.VariableTransformations],
        onVariablesTransformationsChange: @escaping ([ActionLink.VariableTransformations]) -> Void
    )
    func dismissAndReturn(_ result: ActionLink)
    func dismiss()
    func shareFile(_ url: URL)
}
