import UIKit

final class ShareRootViewController: UIViewController {
    // periphery:ignore
    private var serviceLocator: ServiceLocator?
    private var entityDeletedSubscriptionTask: Task<Void, Never>?
    private var coordinator: ShareRootViewCoordinatorProtocol?

    override func viewDidLoad() {
        super.viewDidLoad()
        let externalContent = ShareExternalContent(extensionContext)
        let serviceManager = ServiceManager()
        serviceLocator = serviceManager
        serviceManager.register(MainModule(currentAuthor: .shareExtension))
        serviceManager.register(service: externalContent as ExternalContent)

        if externalContent.hasContentConforming(to: FildRequest()) {
            coordinator = serviceManager.make(factory: ActionLinkViewCoordinator.init, parameters: self)
        } else {
            coordinator = serviceManager.make(factory: ShareContentViewCoordinator.init, parameters: self)
        }
        coordinator?.start()

        entityDeletedSubscriptionTask = Task { [weak self, weak coordinator] in
            for await _ in NotificationCenter.default.notifications(named: .displayableEntityHasBeenDeleted).map({ _ in () }) {
                guard let self else { return }
                for vc in children {
                    vc.willMove(toParent: nil)
                    vc.view.removeFromSuperview()
                    vc.removeFromParent()
                }
                coordinator?.start()
            }
        }

        #if DEBUG
        Task {
            for await _ in NotificationCenter.default.notifications(named: .detectedMotionShake).map({ _ in }) {
                coordinator?.showDebugPanel()
            }
        }
        #endif
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isMovingFromParent {
            entityDeletedSubscriptionTask?.cancel()
            entityDeletedSubscriptionTask = nil
            extensionContext?.cancelRequest(withError: CancelShareExtensionError())
        }
    }

    func addContentViewController(vc: UIViewController) {
        addChild(vc)
        vc.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(vc.view)
        NSLayoutConstraint.activate([
            vc.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            vc.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            vc.view.topAnchor.constraint(equalTo: view.topAnchor),
            vc.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        vc.didMove(toParent: self)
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

struct CancelShareExtensionError: Error {}
