import UIKit

struct PremiumLimitWarningCoordinatorFactory {
    let factory: (UIViewController) -> PremiumLimitWarningCoordinatorProtocol

    func callAsFunction(vc: UIViewController) -> PremiumLimitWarningCoordinatorProtocol {
        factory(vc)
    }
}
