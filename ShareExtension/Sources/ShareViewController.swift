import UIKit

final class ShareViewController: UINavigationController {
    private var task: Task<Void, Never>?
    private var serviceLocator: ServiceLocator?

    override func viewDidLoad() {
        super.viewDidLoad()
        let externalContent = ShareExternalContent(extensionContext)
        let serviceManager = ServiceManager()
        serviceManager.register(MainModule(currentAuthor: .shareExtension, externalContent: externalContent))
        let factory = ScreenFactory(serviceManager)
        serviceLocator = serviceManager
        setViewControllers([ShareRootViewController(rootViewController: factory.makeFoldersListView())], animated: false)
        task = Task { [weak self, weak factory] in
            for await _ in NotificationCenter.default.notifications(named: .displayableEntityHasBeenDeleted).map({ _ in () }) {
                guard let factory else { return }
                self?.setViewControllers([ShareRootViewController(rootViewController: factory.makeFoldersListView())], animated: false)
            }
        }

        #if DEBUG
        Task {
            for await _ in NotificationCenter.default.notifications(named: .detectedMotionShake).map({ _ in }) {
                let vc = factory.makeDebugPanel()
                present(vc, animated: true)
            }
        }
        #endif
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        task?.cancel()
        task = nil
        extensionContext?.cancelRequest(withError: CancelShareExtensionError())
    }

    #if DEBUG
    public override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            NotificationCenter.default.post(name: .detectedMotionShake, object: nil)
        }
        super.motionEnded(motion, with: event)
    }
    #endif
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
        view.backgroundColor = .systemBackground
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
