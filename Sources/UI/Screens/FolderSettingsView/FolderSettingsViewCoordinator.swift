import UIKit
import SwiftUI

final class FolderSettingsViewCoordinator: BaseModalCoordinator<Folder> {
    var coordinator: FolderTemplatePickerCoordinator?
    let screenFactory: ScreenFactory
    let folder: Folder?

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, folder: Folder?, onFinish: @escaping (Folder?) -> Void) {
        self.screenFactory = screenFactory
        self.folder = folder
        super.init(navigationController, onFinish: onFinish)
    }

    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
        coordinator = FolderTemplatePickerCoordinator(navigationController: navigationController, screenFactory: screenFactory, onFinish: { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.coordinator = nil
        })
        coordinator?.start()
    }

    func start() {
//        let vc = screenFactory.makeFolderView(folder, coordinator: self)
//        super.start(vc: vc)
    }
}

final class FolderSettingsViewCoordinator2: BaseModalCoordinator2<Folder> {
    var coordinator: FolderTemplatePickerCoordinator?
    let screenFactory: ScreenFactory
    let serviceLocator: ServiceLocator
    let folder: Folder?

    init(viewController: UIViewController, screenFactory: ScreenFactory, serviceLocator: ServiceLocator, folder: Folder?, onFinish: @escaping (Folder?) -> Void) {
        self.screenFactory = screenFactory
        self.serviceLocator = serviceLocator
        self.folder = folder
        super.init(viewController, onFinish: onFinish)
    }

    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
//        coordinator = FolderTemplatePickerCoordinator(navigationController: navigationController, screenFactory: screenFactory, onFinish: { [weak self] note in
//            if let note {
//                onFinish(note)
//            }
//            self?.coordinator = nil
//        })
//        coordinator?.start()
        navigator.push(Screen.foldersList)
    }

    func start() {
        let viewModel = serviceLocator.make(factory: FolderSettingsViewModel.init, parameters: self, folder)
        let view = FolderSettingsView(viewModel: viewModel)
        super.start(view: view) { screen in
            switch screen {
            case .foldersList:
                Text("Folders list")
            case .actionLinks:
                Text("Folders list")
            case .trash:
                Text("Folders list")
            case .importContentView:
                Text("Folders list")
            case .notesList(let folder):
                Text("Folders list")
            default:
                Text("Folders list")
            }
        }
    }
}
