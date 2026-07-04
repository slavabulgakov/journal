import SwiftUI

struct RecentActionsTabNavigationView: View {
    var viewModel: RecentActionsViewModel

    var body: some View {
        NavigationView {
            RecentActionsScreen(viewModel: viewModel)
        }
    }
}
