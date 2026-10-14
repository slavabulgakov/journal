import UIKit
import SwiftUI

@MainActor
final class AllNotesTabCoordinator: NSObject {
    lazy var viewController: UIViewController = { @MainActor in
        let notes = serviceLocator.make(factory: AllNotesTabNavigationStack.init, parameters: navigationState, self)
        let vc = UIHostingController(rootView: notes)
        vc.tabBarItem = UITabBarItem(title: "All notes", image: UIImage(systemName: "list.bullet"), tag: 1)
        return vc
    }()
    
    private var childCoordinators = [AnyObject]()
    private let navigationState = NavigationState<AllNotesTabRoute>()
    private let serviceLocator: ServiceLocator
    private let showNote: (Note) -> Void

    init(_ serviceLocator: ServiceLocator, showNote: @escaping (Note) -> Void) {
        self.serviceLocator = serviceLocator
        self.showNote = showNote
    }

    func start() {
        navigateToStartScreen()
    }

    func navigateToStartScreen() {
        viewController.dismiss(animated: false)
        navigationState.reset(to: [.allNotes])
    }
}

extension AllNotesTabCoordinator: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        guard
            tabBarController.selectedViewController === viewController,
            viewController === self.viewController
        else {
            return true
        }
        if navigationState.path.count == 0 {
            navigateToStartScreen()
        } else if let collectionView = findCollectionView(in: viewController.view) {
            collectionView.scrollRectToVisible(CGRect(x: 0, y: 0, width: 1, height: 1), animated: true)
        }
        return false
    }

    private func findCollectionView(in view: UIView) -> UICollectionView? {
        if let collectionView = view as? UICollectionView {
            return collectionView
        }
        for subview in view.subviews {
            if let collectionView = findCollectionView(in: subview) {
                return collectionView
            }
        }
        return nil
    }
}

extension AllNotesTabCoordinator: FoldersListScreenCoordinator {
    func showNotes(for folder: Folder) {
        navigationState.push(.notesList(.init(folder)))
    }

    func showAllNotes() {
        navigationState.push(.allNotes)
    }

    func showTrash() {
        navigationState.push(.trash)
    }

    func showNotesFolder() {
        navigationState.push(.notesFolder)
    }

    func showPremiumLimitWarning(maxFoldersCount: Int, currentFoldersCount: Int, onFinish: @escaping (Bool) -> Void) {
        var coordinator: PremiumLimitWarningCoordinator!
        coordinator = serviceLocator.make(factory: PremiumLimitWarningCoordinator.init, parameters: viewController)
        childCoordinators.append(coordinator)
        coordinator.start(
            maxFreeItemsCount: maxFoldersCount,
            currentItemsCount: currentFoldersCount,
            itemType: .folders,
            onFinish: { [weak self] success in
                self?.childCoordinators.removeAll(where: { $0 === coordinator })
                coordinator = nil
                onFinish(success)
            })
    }
}

extension AllNotesTabCoordinator: TrashViewCoordinator, NotesListScreenCoordinator {
    func show(_ note: Note) {
        showNote(note)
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

    func showImportContentView(_ externalContent: any ExternalContent, in folder: EntityID<Folder>?) {
        let serviceLocator = serviceLocator.newScope { sm in
            sm.register(service: externalContent as ExternalContent)
            sm.register { (sl: ServiceLocator) -> EntityID<Folder>? in
                folder
            }
        }
        var coordinator: ImportContentViewCoordinator!
        let onFinish: () -> Void = { [weak self] in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        }
        coordinator = serviceLocator.make(factory: ImportContentViewCoordinator.init, parameters: viewController, onFinish)
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showPremiumLimitWarning(maxNotesCount: Int, activeNotesCount: Int, onFinish: @escaping (Bool) -> Void) {
        var coordinator: PremiumLimitWarningCoordinator!
        coordinator = serviceLocator.make(factory: PremiumLimitWarningCoordinator.init, parameters: viewController)
        childCoordinators.append(coordinator)
        coordinator.start(
            maxFreeItemsCount: maxNotesCount,
            currentItemsCount: activeNotesCount,
            itemType: .notes,
            onFinish: { [weak self] success in
                self?.childCoordinators.removeAll(where: { $0 === coordinator })
                coordinator = nil
                onFinish(success)
            })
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
