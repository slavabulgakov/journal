import UIKit
import CoreData
import SwiftUI

final class ImportCustomFieldDefinitionViewCoordinator: CustomFieldDefinitionViewCoordinatorProtocol, ImportContentContainerCoordinator {
    let serviceLocator: ServiceLocator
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

    init(_ container: ImportContentContainer, serviceLocator: ServiceLocator, externalContent: ExternalContent, contextProvider: ContextProvider) {
        self.container = container
        self.serviceLocator = serviceLocator
        self.externalContent = externalContent
        self.contextProvider = contextProvider
    }

    private func makeCustomFieldDefinitionViewController() async throws(JournalError) -> UIViewController {
        let transferContainer = try await externalContent.load(FildRequest())
        let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        context.parent = contextProvider.viewContext
        let customFieldDefinition = CustomFieldDefinition.insert(transferContainer.content, into: context)
        let view = serviceLocator.make(factory: CustomFieldDefinitionView.init, parameters: .import(.init(customFieldDefinition)), self)
        return UIHostingController(rootView: NavigationStack { view })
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

    func dismiss() {
        container?.cancel()
    }

    func dismissAndReturn(_ result: CustomFieldDefinition) {
        container?.cancel()
    }

    func shareFile(_ url: URL) {
    }
}
