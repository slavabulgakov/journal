import UIKit

final class ShareViewController: UINavigationController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let externalContent = ShareExternalContent(extensionContext)
        let factory = ScreenFactory(CoreData(), externalContent: externalContent)
        setViewControllers([ShareRootViewController(rootViewController: factory.makeFoldersListView())], animated: false)
    }
}

final class ShareRootViewController: UIViewController {
    private let rootViewController: UIViewController

    init(rootViewController: UIViewController) {
        self.rootViewController = rootViewController
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeTap)
        )
        addContentViewController()
    }

    private func addContentViewController() {
        let nc = UINavigationController()
        nc.navigationBar.prefersLargeTitles = true
        nc.setViewControllers([rootViewController], animated: false)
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
