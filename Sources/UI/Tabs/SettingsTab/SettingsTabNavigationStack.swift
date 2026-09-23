import SwiftUI

struct SettingsTabNavigationStack: View {
    @ObservedObject var navigationState: NavigationState<SettingsTabRoute>
    var coordinator: SettingsTabCoordinator
    let viewModel: SettingsScreenViewModel
    let serviceLocator: ServiceLocator

    var body: some View {
        NavigationStack(path: $navigationState.path) {
            SettingsScreen(viewModel: viewModel, coordinator: coordinator)
                .navigationDestination(for: SettingsTabRoute.self, destination: {
                    destination(for: $0, serviceLocator: serviceLocator, coordinator: coordinator)
                })
        }
    }

    @ViewBuilder
    func destination(for route: SettingsTabRoute, serviceLocator: ServiceLocator, coordinator: SettingsTabCoordinator) -> some View {
        switch route {
        case .customFieldDefinitions:
            let viewModel = serviceLocator.make(factory: CustomFieldDefinitionsListViewModel.init, parameters: coordinator)
            serviceLocator.make(factory: CustomFieldDefinitionsListView.init, parameters: viewModel)
        case .callerIDSettings:
            CallerIDSettingsView()
        case .help:
            HelpScreen()
        case .customFieldDefinition(let entity):
            serviceLocator.make(factory: CustomFieldDefinitionView.init, parameters: .edit(entity), coordinator)
        }
    }
}
