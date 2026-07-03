import SwiftUI

extension RootCoordinator {
    struct RecentActionsNavigationView: View {
        var viewModel: RecentActionsViewModel

        var body: some View {
            NavigationView {
                RecentActionsScreen(viewModel: viewModel)
            }
        }

        static func makeVC(_ serviceLocator: ServiceLocator, coordinator: RootCoordinator) -> UIViewController {
            let viewModel = serviceLocator.make(factory: RecentActionsViewModel.init, parameters: coordinator)
            let actions = RecentActionsNavigationView(viewModel: viewModel)
            let vc = UIHostingController(rootView: actions)
            vc.tabBarItem = UITabBarItem(title: "Actions", image: UIImage(systemName: "clock.fill"), tag: 0)
            return vc
        }
    }

    struct SettingsNavigationStack: View {
        @ObservedObject var router: Router
        var coordinator: RootCoordinator
        let viewModel: MainListViewModel
        let serviceLocator: ServiceLocator

        var body: some View {
            NavigationStack(path: $router.path) {
                MainListView(viewModel: viewModel, coordinator: coordinator)
                    .navigationDestination(for: Screen.self, destination: {
                        RootCoordinator.destination(for: $0, serviceLocator: serviceLocator, coordinator: coordinator)
                    })
            }
        }

        static func makeVC(
            _ router: Router,
            serviceLocator: ServiceLocator,
            coordinator: RootCoordinator,
        ) -> UIViewController {
            let mainListViewModel = MainListViewModel(coordinator: coordinator)
            let settings = SettingsNavigationStack(router: router, coordinator: coordinator, viewModel: mainListViewModel, serviceLocator: serviceLocator)
            let settingsVC = UIHostingController(rootView: settings)
            settingsVC.tabBarItem = UITabBarItem(title: "Settings", image: UIImage(systemName: "gear"), tag: 2)
            return settingsVC
        }
    }

    @ViewBuilder
    private static func destination(for screen: Screen, serviceLocator: ServiceLocator, coordinator: RootCoordinator) -> some View {
        switch screen {
        case .customFieldDefinitions:
            let viewModel = serviceLocator.make(factory: CustomFieldDefinitionsListViewModel.init, parameters: coordinator)
            serviceLocator.make(factory: CustomFieldDefinitionsListView.init, parameters: viewModel)
        case .callerIDSettings:
            CallerIDSettingsView()
        case .customFieldDefinition(let entity):
            serviceLocator.make(factory: CustomFieldDefinitionView.init, parameters: .edit(entity), coordinator)
        default:
            UnexpectedScreen(screen)
        }
    }
}
