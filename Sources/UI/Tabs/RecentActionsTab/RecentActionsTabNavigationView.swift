import SwiftUI

struct RecentActionsTabNavigationView: View {
    var viewModel: RecentActionsViewModel

    var body: some View {
        NavigationStack {
            RecentActionsScreen(viewModel: viewModel)
        }
    }
}
