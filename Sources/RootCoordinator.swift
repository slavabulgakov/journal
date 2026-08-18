import SwiftUI

@MainActor
final class RootCoordinator: NSObject {
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()
    let window: UIWindow
    private var tabBarController = UITabBarController()
    weak var allNotesTabCoordinator: AllNotesTabCoordinator?
    weak var settingsTabCoordinator: SettingsTabCoordinator?

    lazy var navigationController: UINavigationController = {
        let nc = UINavigationController(rootViewController: tabBarController)
        nc.delegate = self
        return nc
    }()

    var viewController: UIViewController {
        navigationController
    }

    init(window: UIWindow, serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
        self.window = window
    }

    func start() {
        let recentActionsTabCoordinator = RecentActionsTabCoordinator(serviceLocator, showNote: { [weak self] in
            self?.show($0)
        })
        childCoordinators.append(recentActionsTabCoordinator)

        let allNotesTabCoordinator = AllNotesTabCoordinator(serviceLocator, showNote: { [weak self] in
            self?.show($0)
        })
        childCoordinators.append(allNotesTabCoordinator)
        self.allNotesTabCoordinator = allNotesTabCoordinator
        allNotesTabCoordinator.start()

        let settingsTabCoordinator = SettingsTabCoordinator(serviceLocator: serviceLocator)
        settingsTabCoordinator.delegate = self
        childCoordinators.append(settingsTabCoordinator)
        self.settingsTabCoordinator = settingsTabCoordinator

        tabBarController.viewControllers = [
            recentActionsTabCoordinator.viewController,
            allNotesTabCoordinator.viewController,
            settingsTabCoordinator.viewController
        ]
        tabBarController.delegate = allNotesTabCoordinator

        window.rootViewController = viewController
    }

    func navigateToAllNotesScreen() {
        guard let index = tabIndex(of: allNotesTabCoordinator?.viewController) else { return }
        navigationController.popToRootViewController(animated: false)
        tabBarController.selectedIndex = index
        allNotesTabCoordinator?.navigateToStartScreen()
    }

    func navigateToSettingsScreen() {
        guard let index = tabIndex(of: settingsTabCoordinator?.viewController) else { return }
        navigationController.popToRootViewController(animated: false)
        tabBarController.selectedIndex = index
        settingsTabCoordinator?.navigateToStartScreen()
    }

    private func tabIndex(of viewController: UIViewController?) -> Int? {
        guard let index = tabBarController.viewControllers?.firstIndex(where: { $0 === viewController }) else {
            log(.unexpected())
            return nil
        }
        return index
    }

    func showDebugPanel() {
        var coordinator: DebugPanelViewCoordinator!
        coordinator = DebugPanelViewCoordinator(serviceLocator: serviceLocator, viewController: viewController, onFinish: { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showFeedbackPrompt() {
        viewController.present(FeedbackPromptScreen.makeViewController(), animated: true)
    }

    func showFeedback(showShakeToFeedbackToggle: Bool) {
        let screenshot = viewController.view.window!.makeSnapshot()
        let analytics: AnalyticsManagerProtocol = serviceLocator.get()
        let feedbackScreen = FeedbackScreen(screenshot: screenshot, showShakeToFeedbackToggle: showShakeToFeedbackToggle, analytics: analytics)
        viewController.present(UIHostingController(rootView: feedbackScreen), animated: true)
    }

    func show(_ note: Note) {
        let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: EntityID(note), self)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        let vc = UIHostingController(rootView: view)
        viewController.show(vc, sender: nil)
    }

    func showImportContentView(_ externalContent: any ExternalContent) {
        var coordinator: ImportContentViewCoordinator!
        let onFinish: () -> Void = { [weak self] in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        }
        let serviceLocator = serviceLocator.newScope { sm in
            sm.register(service: externalContent as ExternalContent)
        }
        coordinator = serviceLocator.make(factory: ImportContentViewCoordinator.init, parameters: viewController, onFinish)
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: UINavigationControllerDelegate {
    func navigationController(_ navigationController: UINavigationController,
                               willShow viewController: UIViewController,
                               animated: Bool) {
        navigationController.setNavigationBarHidden(
            viewController === navigationController.viewControllers.first,
            animated: animated
        )
    }
}

extension RootCoordinator: NoteViewCoordinatorProtocol, SettingsTabCoordinatorDelegate {}
extension RootCoordinator: RecentActionsScreenCoordinator {
    func openNote(for action: RecentAction) throws(JournalError) {
        guard let note = action.note else {
            throw JournalError.expected(localizedDescription: "Cannot open note.")
        }
        show(note)
    }
}
