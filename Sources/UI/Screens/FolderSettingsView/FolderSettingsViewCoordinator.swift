import UIKit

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
        let vc = screenFactory.makeFolderView(folder, coordinator: self)
        super.start(vc: vc)
    }
}
