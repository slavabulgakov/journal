import UIKit
import Sentry

final class ShareViewController: UIViewController, ImportContentContainer, ImportContentViewCoordinatorProtocol {
    var serviceLocator: ServiceLocator { serviceManager }
    private let serviceManager = ServiceManager()
    private var entityDeletedSubscriptionTask: Task<Void, Never>?
    private var debugPanelActivateTask: Task<Void, Never>?
    private var detectMotionShakeTask: Task<Void, Never>?
    private var feedbackHasActivatedTask: Task<Void, Never>?
    var coordinator: ImportContentContainerCoordinator?
    var container: ImportContentContainer { self }

    override func viewDidLoad() {
        super.viewDidLoad()
        UserDefaults.appGroup.registerDefaults()
        isModalInPresentation = true // don't remove this line until ticket [gz0qbvNJ] is complete
        SentrySDK.start()

        let externalContent = ShareExternalContent(extensionContext)
        serviceManager.register(MainModule(currentAuthor: .shareExtension))
        serviceManager.register(service: externalContent as ExternalContent)
        serviceManager.register { _ in
            BypassPremiumSubscriptionManager() as PremiumSubscriptionManagerProtocol
        }
        serviceManager.register { _ in
            PremiumLimitWarningCoordinatorFactory { vc in
                BypassPremiumLimitWarningCoordinator()
            }
        }

        showContent()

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

        detectMotionShakeTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .detectedMotionShake).map({ _ in }) {
                if UserDefaults.appGroup.bool(forKey: Constants.isShakeToFeedbackEnabled) {
                    self?.coordinator?.showFeedbackPrompt()
                }
            }
        }

        debugPanelActivateTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .debugPanelHasActivated).map({ _ in }) {
                self?.coordinator?.showDebugPanel()
            }
        }
        feedbackHasActivatedTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .feedbackHasActivated).map({ _ in }) {
                self?.coordinator?.showFeedback()
            }
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        entityDeletedSubscriptionTask?.cancel()
        entityDeletedSubscriptionTask = nil
        debugPanelActivateTask?.cancel()
        debugPanelActivateTask = nil
        detectMotionShakeTask?.cancel()
        detectMotionShakeTask = nil
        feedbackHasActivatedTask?.cancel()
        feedbackHasActivatedTask = nil
        extensionContext?.cancelRequest(withError: CancelShareExtensionError())
    }

    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            NotificationCenter.default.post(name: .detectedMotionShake, object: nil)
        }
        super.motionEnded(motion, with: event)
    }

    func cancel() {
        extensionContext?.cancelRequest(withError: CancelShareExtensionError())
    }

    func done() {
        extensionContext?.completeRequest(returningItems: nil)
    }
}

struct CancelShareExtensionError: Error {}
