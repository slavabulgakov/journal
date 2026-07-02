import SwiftUI

@MainActor
final class RootCoordinator: NSObject {
    let router = Router()
    let settingsRouter = Router()
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()
    let window: UIWindow
    private var notesTabVC: UIViewController?

    lazy var viewController: UIViewController = { @MainActor in
        let actions = RecentActionsNavigationView.makeVC(serviceLocator, coordinator: self)
        let notes = NotesNavigationStack.makeVC(router, serviceLocator: serviceLocator, coordinator: self)
        self.notesTabVC = notes
        let settings = SettingsNavigationStack.makeVC(settingsRouter, serviceLocator: serviceLocator, coordinator: self)
        let tabBarVC = UITabBarController()
        tabBarVC.viewControllers = [actions, notes, settings]
        tabBarVC.delegate = self
        let nc = UINavigationController(rootViewController: tabBarVC)
        nc.delegate = self
        return nc
    }()

    init(window: UIWindow, serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
        self.window = window
    }

    func start() {
        window.rootViewController = viewController
        router.reset(to: [.allNotes])
    }

    func navigateToMainListScreen() {
        router.reset(to: [])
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

extension RootCoordinator: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        guard
            viewController === notesTabVC,
            tabBarController.selectedViewController === viewController
        else {
            return true
        }
        if router.path.isEmpty {
            router.reset(to: [.allNotes])
        }
        return false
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

extension RootCoordinator: FoldersListScreenCoordinator {
    func showNotes(for folder: Folder) {
        router.push(.notesList(.init(folder)))
    }

    func showAllNotes() {
        router.push(Screen.allNotes)
    }

    func showTrash() {
        router.push(.trash)
    }

    func showNotesFolder() {
        router.push(Screen.notesFolder)
    }

    func showSettings(for folder: EntityID<Folder>?, onFinish: @escaping (Folder) -> Void) {
        var coordinator: FolderSettingsViewCoordinator!
        coordinator = FolderSettingsViewCoordinator(viewController: viewController, serviceLocator: serviceLocator, folder: folder, onFinish: { [weak self] folder in
            if let folder {
                onFinish(folder)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension RootCoordinator: NotesListScreenCoordinator {
    func show(_ note: Note) {
        let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: EntityID(note), self)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        let vc = UIHostingController(rootView: view)
        viewController.show(vc, sender: nil)
    }

    func addNewNote(to folder: EntityID<Folder>?, onFinish: @escaping (Note) -> Void) {
        var coordinator: NoteViewCoordinator!
        coordinator = NoteViewCoordinator(viewController: viewController, serviceLocator: serviceLocator, folder: folder, onFinish: { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.childCoordinators.removeAll { $0 === coordinator }
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showFolderPicker(onFinish: @escaping (PickedFolder) -> Void) {
        var coordinator: FolderPickerViewCoordinator!
        coordinator = FolderPickerViewCoordinator(viewController: viewController, serviceLocator: serviceLocator, onFinish: { [weak self] folder in
            if let pickedFolder = folder {
                onFinish(pickedFolder)
            }
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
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
extension RootCoordinator: TrashViewCoordinator {}
