import SwiftUI

@MainActor
final class RootCoordinator {
    let router = Router()
    let serviceLocator: ServiceLocator
    var childCoordinators = [AnyObject]()
    let window: UIWindow
    lazy var viewController: UIViewController = {
        let mainListViewModel = MainListViewModel(coordinator: self)
        let mainListView = MainListView(viewModel: mainListViewModel, coordinator: self)
        return router.makeViewController(content: mainListView, destination: { [weak self] screen in
            self?.destination(for: screen)
        })
    }()

    init(window: UIWindow, serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
        self.window = window
    }

    func start() {
        window.rootViewController = viewController
        router.reset(to: [.foldersList, .allNotes])
    }

    func navigate(to note: Note) {
        router.reset(to: [.foldersList, .note(.init(note))])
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

    @ViewBuilder
    private func destination(for screen: Screen) -> some View {
        switch screen {
        case .foldersList:
            serviceLocator.make(factory: FoldersListScreen.init, parameters: self)
        case .customFieldDefinitions:
            let viewModel = serviceLocator.make(factory: CustomFieldDefinitionsListViewModel.init, parameters: self)
            serviceLocator.make(factory: CustomFieldDefinitionsListView.init, parameters: viewModel)
        case .recentActions:
            let viewModel = serviceLocator.make(factory: RecentActionsViewModel.init, parameters: self)
            RecentActionsScreen(viewModel: viewModel)
        case .callerIDSettings:
            CallerIDSettingsView()
        case .customFieldDefinition(let entity):
            serviceLocator.make(factory: CustomFieldDefinitionView.init, parameters: .edit(entity), self)
        case .trash:
            let viewModel = serviceLocator.make(factory: TrashViewModel.init, parameters: self)
            serviceLocator.make(factory: TrashView.init, parameters: viewModel)
        case .notesList(let entity):
            let config = serviceLocator.make(factory: SearchRegularFolderConfig.init, parameters: entity)
            serviceLocator.make(factory: NotesListScreen.init, parameters: .folder(entity), self, config)
        case .allNotes:
            serviceLocator.make(factory: NotesListScreen.init, parameters: .allNotes, self, SearchAllNotesConfig())
        case .notesFolder:
            serviceLocator.make(factory: NotesListScreen.init, parameters: .notes, self, SearchNotesFolderConfig())
        case .note(let entity):
            let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: entity, self)
            let noteViewModel = NoteViewModel(strategy)
            NoteView(viewModel: noteViewModel)
        default:
            UnexpectedScreen(screen)
        }
    }
}

extension RootCoordinator: MainListViewCoordinator {
    func showFoldersList() {
        router.push(.foldersList)
    }
    
    func showCustomFieldDefinitions() {
        router.push(.customFieldDefinitions)
    }

    func showRecentActions() {
        router.push(.recentActions)
    }

    func showCallerIDSettings() {
        router.push(.callerIDSettings)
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
        router.push(.note(.init(note)))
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
    func openNote(for action: ActionEntry) throws(JournalError) {
        let context = serviceLocator.get(ContextProvider.self).viewContext
        guard let uri = URL(string: action.noteObjectURI) else {
            throw JournalError.expected(localizedDescription: "Cannot open note.")
        }
        guard
            let coordinator = context.persistentStoreCoordinator,
            let objectID = coordinator.managedObjectID(forURIRepresentation: uri)
        else {
            throw JournalError.expected(localizedDescription: "Cannot open note.")
        }
        let note = try JournalError.wrap(context.existingObject(with: objectID)) as? Note
        guard let note else {
            throw JournalError.expected(localizedDescription: "Cannot open note.")
        }
        router.push(.note(.init(note)))
    }
}
extension RootCoordinator: CustomFieldDefinitionsListViewCoordinator {
    func show(_ customFieldDefinition: CustomFieldDefinition) {
        router.push(.customFieldDefinition(.init(customFieldDefinition)))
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
