import UIKit

final class ShareRootViewController: UIViewController, ShareContentContainer {
    weak var coordinator: ShareRootViewCoordinator?
    var serviceLocator: ServiceLocator

    init(coordinator: ShareRootViewCoordinator, serviceLocator: ServiceLocator) {
        self.coordinator = coordinator
        self.serviceLocator = serviceLocator
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        coordinator?.showContent()
    }

    func cancel() {
        coordinator?.dismiss()
    }
    
    func done() {
        coordinator?.dismiss()
    }
}
