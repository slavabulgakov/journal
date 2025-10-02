import UIKit

final class FolderPickerViewCoordinator: BaseModalCoordinator<PickedFolder> {
    let screenFactory: ScreenFactory

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, onFinish: @escaping (PickedFolder?) -> Void) {
        self.screenFactory = screenFactory
        super.init(navigationController, onFinish: onFinish)
    }
    
    func start() {
        let vc = screenFactory.makeFolderPickerView(coordinator: self)
        super.start(vc: vc)
    }
}
