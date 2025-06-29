import UIKit
import CoreData

final class ActionLinkViewCoordinator: ActionLinkViewCoordinatorProtocol, ShareRootViewCoordinatorProtocol {
    let screenFactory: ScreenFactory
    var navigationController: UINavigationController {
        actionLinkViewController
    }
    var childCoordinators = [AnyObject]()
    private let externalContent: ExternalContent
    private let contextProvider: ContextProvider
    private weak var shareRootViewController: ShareRootViewController?
    private lazy var actionLinkViewController: UINavigationController = {
        let vc = WaitForDelayedViewController(cancel: dismiss) { @MainActor () throws(JournalError) in
            try await self.makeActionLinkViewController()
        }
        return UINavigationController(rootViewController: vc)
    }()

    init(_ shareRootViewController: ShareRootViewController, screenFactory: ScreenFactory, externalContent: ExternalContent, contextProvider: ContextProvider) {
        self.shareRootViewController = shareRootViewController
        self.screenFactory = screenFactory
        self.externalContent = externalContent
        self.contextProvider = contextProvider
    }

    private func makeActionLinkViewController() async throws(JournalError) -> UIViewController {
        let transferContainer = try await externalContent.load(FildRequest())
        let viewContext = contextProvider.viewContext
        let actionLink = ActionLink.insert(transferContainer.content, into: viewContext)
        return screenFactory.makeActionLinkView(mode: .import(actionLink), coordinator: self)
    }

    func start() {
        shareRootViewController?.addContentViewController(vc: actionLinkViewController)
    }

    func show(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], onFinish: @escaping ([ActionLink.Scheme]) -> Void) {
    }

    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void) {
    }

    func showTransformConfigView(transformConfig: [String: ActionLink.VariableTransforms], onTransformConfigChange: @escaping ([String: ActionLink.VariableTransforms]) -> Void) {
    }

    func dismissAndReturn(_ result: ActionLink) {
        shareRootViewController?.extensionContext?.completeRequest(returningItems: nil)
    }

    func dismiss() {
        shareRootViewController?.extensionContext?.cancelRequest(withError: CancelShareExtensionError())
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
