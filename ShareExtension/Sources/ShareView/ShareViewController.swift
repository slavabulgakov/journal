import UIKit

final class ShareViewController: UINavigationController {
    override func viewDidLoad() {
        super.viewDidLoad()
        setViewControllers([ShareRootViewController()], animated: false)
    }
}

private final class ShareRootViewController: UIViewController {
    private lazy var factory = ScreenFactory(CoreData())
    private lazy var viewModel = ShareViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeTap)
        )
        let activityIndicator = UIActivityIndicatorView()
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: activityIndicator)
        activityIndicator.hidesWhenStopped = true
        activityIndicator.startAnimating()
        viewModel.load(extensionContext) { [weak self] in
            activityIndicator.stopAnimating()
            self?.addContentViewController()
        }
    }

    private func addContentViewController() {
        let nc = UINavigationController()
        nc.navigationBar.prefersLargeTitles = true
        nc.setViewControllers([factory.makeFoldersListView()], animated: false)
        addChild(nc)
        nc.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(nc.view)
        NSLayoutConstraint.activate([
            nc.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            nc.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            nc.view.topAnchor.constraint(equalTo: view.topAnchor),
            nc.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        nc.didMove(toParent: self)
    }

    @objc
    private func closeTap() {
        extensionContext?.cancelRequest(withError: CancelShareExtensionError())
    }

    private struct CancelShareExtensionError: Error {}
}
