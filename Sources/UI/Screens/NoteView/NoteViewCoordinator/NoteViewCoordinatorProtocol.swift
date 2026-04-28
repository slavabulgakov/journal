import UIKit

@MainActor
protocol NoteViewCoordinatorProtocol: AnyObject {
    var viewController: UIViewController { get }
    var serviceLocator: ServiceLocator { get }
    var childCoordinators: [AnyObject] { get set }

    func addCustomFieldDefinition(onFinish: @escaping (CustomFieldDefinition) -> Void)
    func showFile(_ url: URL)
}

extension NoteViewCoordinatorProtocol {
    func addCustomFieldDefinition(onFinish: @escaping (CustomFieldDefinition) -> Void) {
        var coordinator: CustomFieldDefinitionViewCoordinator!
        coordinator = CustomFieldDefinitionViewCoordinator(serviceLocator: serviceLocator, viewController: viewController, onFinish: { [weak self] customFieldDefinition in
            if let customFieldDefinition {
                onFinish(customFieldDefinition)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showFile(_ url: URL) {
        viewController.present(QuickLookPreviewController(url: url), animated: true)
    }
}
