import UIKit

@MainActor
protocol NoteViewCoordinatorProtocol: AnyObject {
    var viewController: UIViewController { get }
    var serviceLocator: ServiceLocator { get }
    var childCoordinators: [AnyObject] { get set }

    func addCustomFieldDefinition(onFinish: @escaping (CustomFieldDefinition) -> Void)
    func showImportFieldsScreen(from externalContent: any ExternalContent, onFinish: @escaping ([Field]) -> Void)
    func showFile(_ url: URL)
    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void)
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

    func showImportFieldsScreen(from externalContent: any ExternalContent, onFinish: @escaping ([Field]) -> Void) {
        var coordinator: NoteViewImportFieldsScreenCoordinator!
        coordinator = serviceLocator.make(factory: NoteViewImportFieldsScreenCoordinator.init, parameters: viewController, externalContent) { [weak self] fields in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
            onFinish(fields ?? [])
        }
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void) {
        var coordinator: FolderPickerViewCoordinator!
        coordinator = FolderPickerViewCoordinator(viewController: viewController, serviceLocator: serviceLocator, onFinish: { [weak self] folder in
            if let folder {
                onFinish(folder)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
