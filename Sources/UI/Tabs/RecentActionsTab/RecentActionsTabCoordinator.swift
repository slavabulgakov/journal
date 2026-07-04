import UIKit
import SwiftUI

@MainActor
final class RecentActionsTabCoordinator: RecentActionsScreenCoordinator {
    lazy var viewController: UIViewController = { @MainActor in
        let viewModel = serviceLocator.make(factory: RecentActionsViewModel.init, parameters: self)
        let actions = RecentActionsTabNavigationView(viewModel: viewModel)
        return UIHostingController(rootView: actions)
    }()
    
    let serviceLocator: ServiceLocator
    private let showNote: (Note) -> Void

    init(_ serviceLocator: ServiceLocator, showNote: @escaping (Note) -> Void) {
        self.serviceLocator = serviceLocator
        self.showNote = showNote
    }

    func start() {
        viewController.tabBarItem = UITabBarItem(title: "Actions", image: UIImage(systemName: "clock.fill"), tag: 0)
    }

    func openNote(for action: RecentAction) throws(JournalError) {
        guard let note = action.note else {
            throw JournalError.expected(localizedDescription: "Cannot open note.")
        }
        showNote(note)
    }
}
