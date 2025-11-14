import UIKit

@MainActor
protocol ActionLinkViewCoordinatorProtocol: AnyObject, TransformConfigViewCoordinator {
    var viewController: UIViewController { get }
    var serviceLocator: ServiceLocator { get }
    var childCoordinators: [AnyObject] { get set }
    var navigator: NavigationStackCoordinator { get }
    func show(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], onFinish: @escaping ([ActionLink.Scheme]) -> Void)
    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void)
    func showTransformConfigView(
        transformConfig: [String: ActionLink.VariableTransforms],
        onTransformConfigChange: @escaping ([String: ActionLink.VariableTransforms]) -> Void
    )
    func dismissAndReturn(_ result: ActionLink)
    func dismiss()
    func shareFile(_ url: URL)
}
