import SwiftUI

struct SettingsTabNavigationStack: View {
    @ObservedObject var navigationState: NavigationState<Screen>
    var coordinator: SettingsTabCoordinator
    let viewModel: SettingsScreenViewModel
    let serviceLocator: ServiceLocator

    var body: some View {
        NavigationStack(path: $navigationState.path) {
            SettingsScreen(viewModel: viewModel, coordinator: coordinator)
                .navigationDestination(for: Screen.self, destination: {
                    destination(for: $0, serviceLocator: serviceLocator, coordinator: coordinator)
                })
        }
    }

    @ViewBuilder
    func destination(for screen: Screen, serviceLocator: ServiceLocator, coordinator: SettingsTabCoordinator) -> some View {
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
