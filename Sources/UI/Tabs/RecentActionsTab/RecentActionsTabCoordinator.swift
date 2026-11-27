import UIKit
import SwiftUI

@MainActor
final class RecentActionsTabCoordinator: RecentActionsScreenCoordinator {
    lazy var viewController: UIViewController = { @MainActor in
        let viewModel = serviceLocator.make(factory: RecentActionsViewModel.init, parameters: self)
        let actions = serviceLocator.make(factory: RecentActionsTabNavigationView.init, parameters: viewModel)
        let vc = UIHostingController(rootView: actions)
        vc.tabBarItem = UITabBarItem(title: String(localized: "Actions"), image: UIImage(systemName: "clock.fill"), tag: 0)
        return vc
    }()
    
    private let serviceLocator: ServiceLocator
    private let showNote: (Note) -> Void

    init(_ serviceLocator: ServiceLocator, showNote: @escaping (Note) -> Void) {
        self.serviceLocator = serviceLocator
        self.showNote = showNote
    }

    func openNote(for action: RecentAction) throws(JournalError) {
        guard let note = action.note else {
            throw .expected("Cannot open note.")
        }
        showNote(note)
    }
}
