import UIKit
import CoreData

final class ImportActionLinkViewCoordinator: ActionLinkViewCoordinatorProtocol, ImportContentContainerCoordinator {
    let screenFactory: ScreenFactory
    var navigationController: UINavigationController {
        actionLinkViewController
    }
    var childCoordinators = [AnyObject]()
    private let externalContent: ExternalContent
    private let contextProvider: ContextProvider
    private weak var сontainer: ImportContentContainer?
    private lazy var actionLinkViewController: UINavigationController = {
        let vc = WaitForDelayedViewController(cancel: dismiss) { @MainActor () throws(JournalError) in
            try await self.makeActionLinkViewController()
        }
        return UINavigationController(rootViewController: vc)
    }()

    init(_ сontainer: ImportContentContainer, screenFactory: ScreenFactory, externalContent: ExternalContent, contextProvider: ContextProvider) {
        self.сontainer = сontainer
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
        сontainer?.addContentViewController(vc: actionLinkViewController)
    }

    func show(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], onFinish: @escaping ([ActionLink.Scheme]) -> Void) {
    }

    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void) {
    }

    func showTransformConfigView(transformConfig: [String: ActionLink.VariableTransforms], onTransformConfigChange: @escaping ([String: ActionLink.VariableTransforms]) -> Void) {
    }

    func dismissAndReturn(_ result: ActionLink) {
        сontainer?.cancel()
    }

    func dismiss() {
        сontainer?.cancel()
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
