import RevenueCat
import Foundation

final class PremiumSubscriptionManager: NSObject, ObservableObject, PurchasesDelegate, PremiumSubscriptionManagerProtocol {
    @Published var hasPremiumSubscription: Bool = false

    override init() {
        super.init()
        guard let apiKey = Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String, !apiKey.isEmpty else {
            log(.unexpected(reason: "Missing RevenueCat API key"))
            return
        }
        Purchases.configure(withAPIKey: apiKey)
        Purchases.shared.delegate = self
        Purchases.shared.getCustomerInfo { [weak self] customerInfo, _ in
            self?.updateStatus(from: customerInfo)
        }
    }

    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        updateStatus(from: customerInfo)
    }

    private func updateStatus(from customerInfo: CustomerInfo?) {
        hasPremiumSubscription = customerInfo?.entitlements["fild_plus"]?.isActive == true
    }
}
