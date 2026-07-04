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
}
