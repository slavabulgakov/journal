import SwiftUI

@MainActor
final class RootCoordinator: NSObject {
    let settingsRouter = Router()
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()
    let window: UIWindow
    private var tabBarController = UITabBarController()
    weak var allNotesTabCoordinator: AllNotesTabCoordinator?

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
        let actions = RecentActionsNavigationView.makeVC(serviceLocator, coordinator: self)
        let settings = SettingsNavigationStack.makeVC(settingsRouter, serviceLocator: serviceLocator, coordinator: self)

        let allNotesTabCoordinator = AllNotesTabCoordinator(serviceLocator, showNote: { [weak self] in
            self?.show($0)
        })
        childCoordinators.append(allNotesTabCoordinator)
        self.allNotesTabCoordinator = allNotesTabCoordinator
        allNotesTabCoordinator.start()

        tabBarController.viewControllers = [actions, allNotesTabCoordinator.viewController, settings]
        tabBarController.delegate = allNotesTabCoordinator

        window.rootViewController = viewController
    }

    func navigateToAllNotesScreen() {
        navigationController.popToRootViewController(animated: false)
        tabBarController.selectedIndex = 1
        allNotesTabCoordinator?.navigateToStartScreen()
    }

    func navigateToMainListScreen() {
        navigationController.popToRootViewController(animated: false)
        tabBarController.selectedIndex = 2
        settingsRouter.reset(to: [])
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
        let feedbackScreen = FeedbackScreen(screenshot: screenshot, showShakeToFeedbackToggle: showShakeToFeedbackToggle)
        viewController.present(UIHostingController(rootView: feedbackScreen), animated: true)
    }

    func show(_ note: Note) {
        let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: EntityID(note), self)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        let vc = UIHostingController(rootView: view)
        viewController.show(vc, sender: nil)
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

extension RootCoordinator: MainListViewCoordinator {
    func showCustomFieldDefinitions() {
        settingsRouter.push(.customFieldDefinitions)
    }

    func showCallerIDSettings() {
        settingsRouter.push(.callerIDSettings)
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

extension RootCoordinator: NoteViewCoordinatorProtocol {}
extension RootCoordinator: RecentActionsScreenCoordinator {
    func openNote(for action: RecentAction) throws(JournalError) {
        guard let note = action.note else {
            throw JournalError.expected(localizedDescription: "Cannot open note.")
        }
        show(note)
    }
}
extension RootCoordinator: CustomFieldDefinitionsListViewCoordinator {
    func show(_ customFieldDefinition: CustomFieldDefinition) {
        settingsRouter.push(.customFieldDefinition(.init(customFieldDefinition)))
    }

    func showCustomFieldDefinitionsGallery() {
        var coordinator: CustomFieldDefinitionsGalleryCoordinator!
        coordinator = serviceLocator.make(factory: CustomFieldDefinitionsGalleryCoordinator.init, parameters: viewController, { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
extension RootCoordinator: CustomFieldDefinitionViewCoordinatorProtocol {}
