import UIKit

final class ShareViewController: UINavigationController {
    private var task: Task<Void, Never>?

    override func viewDidLoad() {
        super.viewDidLoad()
        let externalContent = ShareExternalContent(extensionContext)
        let factory = ScreenFactory(CoreData(), externalContent: externalContent)
        setViewControllers([ShareRootViewController(rootViewController: factory.makeFoldersListView())], animated: false)
        task = Task { [weak self, weak factory] in
            for await _ in NotificationCenter.default.notifications(named: .displayableEntityHasBeenDeleted).map({ _ in () }) {
                guard let factory else { return }
                self?.setViewControllers([ShareRootViewController(rootViewController: factory.makeFoldersListView())], animated: false)
            }
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        task?.cancel()
        task = nil
        extensionContext?.cancelRequest(withError: CancelShareExtensionError())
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
}

private struct CancelShareExtensionError: Error {}
