import UIKit

final class ImportContentViewController: UIViewController, ImportContentContainer {
    weak var coordinator: ImportContentViewCoordinator?

    init(coordinator: ImportContentViewCoordinator) {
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
