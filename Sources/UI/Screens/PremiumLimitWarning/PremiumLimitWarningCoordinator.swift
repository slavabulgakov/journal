import SwiftUI
import RevenueCatUI
import RevenueCat

@MainActor
final class PremiumLimitWarningCoordinator: NSObject {
    private let viewController: UIViewController
    private let premiumSubscriptionManager: PremiumSubscriptionManager
    private var warningController: UIViewController?
    private var onFinish: ((Bool) -> Void)?

    init(viewController: UIViewController, premiumSubscriptionManager: PremiumSubscriptionManager) {
        self.viewController = viewController
        self.premiumSubscriptionManager = premiumSubscriptionManager
    }
}

extension PremiumLimitWarningCoordinator: PremiumLimitWarningCoordinatorProtocol {
    func start(maxFreeItemsCount: Int, currentItemsCount: Int, itemType: PremiumLimitWarningItemType, onFinish: @escaping (Bool) -> Void) {
        self.onFinish = onFinish
        let warningView = PremiumLimitWarning(
            maxFreeItemsCount: maxFreeItemsCount,
            currentItemsCount: currentItemsCount,
            itemType: itemType,
            onUnlockButtonTap: { [weak self] in
                self?.warningController?.dismiss(animated: true) {
                    self?.showPaywall()
                }
            }
        )
        let vc = UIHostingController(rootView: warningView)
        vc.sheetPresentationController?.detents = [.custom(resolver: { _ in 400 })]
        vc.presentationController?.delegate = self
        warningController = vc
        viewController.present(vc, animated: true)
    }

    private func showPaywall() {
        let vc = PaywallViewController()
        vc.delegate = self
        viewController.present(vc, animated: true)
    }
}

extension PremiumLimitWarningCoordinator: @MainActor PaywallViewControllerDelegate {
    func paywallViewControllerWasDismissed(_ controller: PaywallViewController) {
        onFinish?(premiumSubscriptionManager.hasPremiumSubscription)
    }
}

extension PremiumLimitWarningCoordinator: UIAdaptivePresentationControllerDelegate {
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        onFinish?(false)
    }
}
