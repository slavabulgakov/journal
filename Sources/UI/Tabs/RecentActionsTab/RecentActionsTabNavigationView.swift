import SwiftUI

struct RecentActionsTabNavigationView: View {
    var viewModel: RecentActionsViewModel
    let serviceLocator: ServiceLocator
    let analytics: AnalyticsManagerProtocol

    var body: some View {
        NavigationStack {
            serviceLocator.make(factory: RecentActionsScreen.init, parameters: viewModel)
        }
        .environment(\.analytics, analytics)
    }
}
