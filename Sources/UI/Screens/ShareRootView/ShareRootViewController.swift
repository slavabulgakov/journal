import UIKit

final class ShareRootViewController: UIViewController, ShareContentContainer {
    weak var coordinator: ShareRootViewCoordinator?

    init(coordinator: ShareRootViewCoordinator) {
        self.coordinator = coordinator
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
