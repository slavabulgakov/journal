import UIKit
import Combine
import CoreData

final class ImportActionLinkViewCoordinator: ActionLinkViewCoordinatorProtocol, ImportContentContainerCoordinator {
    let serviceLocator: ServiceLocator
    let navigator = NavigationStackCoordinator()
    lazy var viewController: UIViewController = {
        let vc = LoadingViewController(cancel: dismiss)
        return UINavigationController(rootViewController: vc)
    }()
    var childCoordinators = [AnyObject]()
    private let externalContent: ExternalContent
    private let contextProvider: ContextProvider
    private weak var container: ImportContentContainer?

    init(_ сontainer: ImportContentContainer, serviceLocator: ServiceLocator, externalContent: ExternalContent, contextProvider: ContextProvider) {
        self.container = сontainer
        self.serviceLocator = serviceLocator
        self.externalContent = externalContent
        self.contextProvider = contextProvider
    }

    private func makeActionLinkViewController() async throws(JournalError) -> UIViewController {
        let transferContainer = try await externalContent.load(FildRequest())
        let viewContext = contextProvider.viewContext
        let actionLink = ActionLink.insert(transferContainer.content, into: viewContext)
        let view = serviceLocator.make(factory: ActionLinkView.init, parameters: .import(actionLink), self)
        return navigator.makeViewController(content: view, destination: { _ in })
    }

    func start() {
        Task {
            let initialVC = viewController
            container?.addContentViewController(vc: initialVC)
            do throws(JournalError) {
                viewController = try await makeActionLinkViewController()
                container?.addContentViewController(vc: viewController)
            } catch {
                container?.presentError(error) { [container] in
                    container?.dismiss(animated: true)
                }
            }
            container?.removeContentViewController(vc: initialVC)
        }
    }

    func show(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], onFinish: @escaping ([ActionLink.Scheme]) -> Void) {
    }

    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void) {
    }

    func showTransformConfigView(transformConfig: [String: ActionLink.VariableTransforms], onTransformConfigChange: @escaping ([String: ActionLink.VariableTransforms]) -> Void) {
    }

    func dismiss() {
        container?.cancel()
    }

    func dismissAndReturn(_ result: ActionLink) {
        container?.cancel()
    }

    func shareFile(_ url: URL) {
    }

    func showTransformView(transform: ActionLink.Transform?, transforms: [ActionLink.Transform], onFinish: @escaping ([ActionLink.Transform]) -> Void) {
    }

#if DEBUG
    func showDebugPanel() {
    }
#endif
}
