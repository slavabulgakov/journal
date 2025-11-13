import UIKit
import SwiftUI

final class FolderSettingsViewCoordinator: BaseModalCoordinator2<Folder> {
    var coordinator: FolderTemplatePickerCoordinator?
    let serviceLocator: ServiceLocator
    let folder: Folder?

    init(viewController: UIViewController, serviceLocator: ServiceLocator, folder: Folder?, onFinish: @escaping (Folder?) -> Void) {
        self.serviceLocator = serviceLocator
        self.folder = folder
        super.init(viewController, onFinish: onFinish)
    }

    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
        coordinator = FolderTemplatePickerCoordinator(viewController: viewController, serviceLocator: serviceLocator, onFinish: { [weak self] note in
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
