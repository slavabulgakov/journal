import UIKit
import SwiftUI

@MainActor
final class SettingsTabCoordinator {
    lazy var viewController: UIViewController = {
        let viewModel = SettingsScreenViewModel(coordinator: self)
        let settings = SettingsTabNavigationStack(
            router: router,
            coordinator: self,
            viewModel: viewModel,
            serviceLocator: serviceLocator
        )
        let vc = UIHostingController(rootView: settings)
        vc.tabBarItem = UITabBarItem(title: "Settings", image: UIImage(systemName: "gear"), tag: 2)
        return vc
    }()
    
    var childCoordinators = [AnyObject]()
    private let router = Router()
    private let serviceLocator: ServiceLocator
    weak var delegate: SettingsTabCoordinatorDelegate?

    init(serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
    }

    func navigateToStartScreen() {
        router.reset(to: [])
    }
}

extension SettingsTabCoordinator: SettingsScreenCoordinator {
    func showCustomFieldDefinitions() {
        router.push(.customFieldDefinitions)
    }

    func showCallerIDSettings() {
        router.push(.callerIDSettings)
    }

    func showImportContentView(_ externalContent: any ExternalContent) {
        delegate?.showImportContentView(externalContent)
    }
}

extension SettingsTabCoordinator: CustomFieldDefinitionsListViewCoordinator {
    func addCustomFieldDefinition(onFinish: @escaping (CustomFieldDefinition) -> Void) {
        delegate?.addCustomFieldDefinition(onFinish: onFinish)
    }
    
    func show(_ customFieldDefinition: CustomFieldDefinition) {
        router.push(.customFieldDefinition(.init(customFieldDefinition)))
    }

    func showCustomFieldDefinitionsGallery() {
        var coordinator: CustomFieldDefinitionsGalleryCoordinator!
        coordinator = serviceLocator.make(factory: CustomFieldDefinitionsGalleryCoordinator.init, parameters: viewController, { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
extension SettingsTabCoordinator: CustomFieldDefinitionViewCoordinatorProtocol {}

@MainActor
protocol SettingsTabCoordinatorDelegate: AnyObject {
    func addCustomFieldDefinition(onFinish: @escaping (CustomFieldDefinition) -> Void)
    func showImportContentView(_ externalContent: any ExternalContent)
}
