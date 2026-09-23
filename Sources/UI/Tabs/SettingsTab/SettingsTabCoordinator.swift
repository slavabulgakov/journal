import UIKit
import SwiftUI

@MainActor
final class SettingsTabCoordinator {
    lazy var viewController: UIViewController = { @MainActor in
        let viewModel = serviceLocator.make(factory: SettingsScreenViewModel.init, parameters: self)
        let settings = SettingsTabNavigationStack(
            navigationState: navigationState,
            coordinator: self,
            viewModel: viewModel,
            serviceLocator: serviceLocator
        )
        let vc = UIHostingController(rootView: settings)
        vc.tabBarItem = UITabBarItem(title: "Settings", image: UIImage(systemName: "gear"), tag: 2)
        return vc
    }()
    
    var childCoordinators = [AnyObject]()
    private let navigationState = NavigationState<SettingsTabRoute>()
    private let serviceLocator: ServiceLocator
    weak var delegate: SettingsTabCoordinatorDelegate?

    init(serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
    }

    func navigateToStartScreen() {
        viewController.dismiss(animated: false)
        navigationState.reset(to: [])
    }
}

extension SettingsTabCoordinator: SettingsScreenCoordinator {
    func showCustomFieldDefinitions() {
        navigationState.push(.customFieldDefinitions)
    }

    func showCallerIDSettings() {
        navigationState.push(.callerIDSettings)
    }

    func showHelp() {
        navigationState.push(.help)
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
        navigationState.push(.customFieldDefinition(.init(customFieldDefinition)))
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
