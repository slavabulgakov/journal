import UIKit
import SwiftUI

final class FolderSettingsViewCoordinator: EmptyRouteModalCoordinator<Folder> {
    var coordinator: FolderTemplatePickerCoordinator?
    let serviceLocator: ServiceLocator
    let folder: EntityID<Folder>?

    init(viewController: UIViewController, serviceLocator: ServiceLocator, folder: EntityID<Folder>?, onFinish: @escaping (Folder?) -> Void) {
        self.serviceLocator = serviceLocator
        self.folder = folder
        super.init(viewController, onFinish: onFinish)
    }

    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
        coordinator = serviceLocator.make(factory: FolderTemplatePickerCoordinator.init, parameters: viewController, { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.coordinator = nil
        })
        coordinator?.start()
    }

    func start() {
        let viewModel = serviceLocator.make(factory: FolderSettingsViewModel.init, parameters: self, folder)
        let view = FolderSettingsView(viewModel: viewModel)
        super.start(view: view)
    }
}
