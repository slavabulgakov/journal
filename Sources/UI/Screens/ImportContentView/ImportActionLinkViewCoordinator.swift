import UIKit
import CoreData

final class ImportCustomFieldDefinitionsViewCoordinator: CustomFieldDefinitionViewCoordinatorProtocol, ImportContentContainerCoordinator {
    let serviceLocator: ServiceLocator
    let router = Router()
    var viewController: UIViewController {
        guard let customFieldDefinitionViewController else {
            log(.unexpected(reason: "CustomFieldDefinitionViewController is not set"))
            return loadingViewController
        }
        return customFieldDefinitionViewController
    }
    var childCoordinators = [AnyObject]()
    private lazy var loadingViewController: UIViewController = {
        let vc = LoadingViewController(cancel: { [weak self] in self?.dismiss() })
        return UINavigationController(rootViewController: vc)
    }()
    private weak var customFieldDefinitionViewController: UIViewController?
    private let externalContent: ExternalContent
    private let contextProvider: ContextProvider
    private weak var container: ImportContentContainer?

    init(_ сontainer: ImportContentContainer, serviceLocator: ServiceLocator, externalContent: ExternalContent, contextProvider: ContextProvider) {
        self.container = сontainer
        self.serviceLocator = serviceLocator
        self.externalContent = externalContent
        self.contextProvider = contextProvider
    }

    private func makeCustomFieldDefinitionViewController() async throws(JournalError) -> UIViewController {
        let transferContainer = try await externalContent.load(FildRequest())
        let viewContext = contextProvider.viewContext
        let customFieldDefinition = CustomFieldDefinition.insert(transferContainer.content, into: viewContext)
        let view = serviceLocator.make(factory: CustomFieldDefinitionView.init, parameters: .import(.init(customFieldDefinition)), self)
        return router.makeViewController(content: view, destination: { _ in })
    }

    func start() {
        Task {
            container?.addContentViewController(vc: loadingViewController)
            do throws(JournalError) {
                let viewController = try await makeCustomFieldDefinitionViewController()
                container?.addContentViewController(vc: viewController)
                customFieldDefinitionViewController = viewController
            } catch {
                container?.presentError(error) { [container] in
                    container?.dismiss(animated: true)
                }
            }
            container?.removeContentViewController(vc: loadingViewController)
        }
    }

    func show(_ action: CustomFieldDefinition.Action?, actions: [CustomFieldDefinition.Action], onFinish: @escaping ([CustomFieldDefinition.Action]) -> Void) {
    }

    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void) {
    }

    func showTransformConfigView() {
    }

    func dismiss() {
        container?.cancel()
    }

    func dismissAndReturn(_ result: CustomFieldDefinition) {
        container?.cancel()
    }

    func shareFile(_ url: URL) {
    }

    func showTransformView(transform: CustomFieldDefinition.Transform?, transforms: [CustomFieldDefinition.Transform], onFinish: @escaping ([CustomFieldDefinition.Transform]) -> Void) {
    }
}
