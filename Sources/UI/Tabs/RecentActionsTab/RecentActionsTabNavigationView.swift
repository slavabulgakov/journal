import SwiftUI

struct RecentActionsTabNavigationView: View {
    var viewModel: RecentActionsViewModel
    let serviceLocator: ServiceLocator

    var body: some View {
        NavigationStack {
            serviceLocator.make(factory: RecentActionsScreen.init, parameters: viewModel)
        }
    }
}
