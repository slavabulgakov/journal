import UIKit

@MainActor
protocol PremiumLimitWarningCoordinatorProtocol: AnyObject {
    func start(
        maxFreeItemsCount: Int,
        currentItemsCount: Int,
        itemType: PremiumLimitWarningItemType,
        onFinish: @escaping (Bool) -> Void
    )
}
