final class BypassPremiumLimitWarningCoordinator: PremiumLimitWarningCoordinatorProtocol {
    func start(
        maxFreeItemsCount: Int,
        currentItemsCount: Int,
        itemType: PremiumLimitWarningItemType,
        onFinish: @escaping (Bool) -> Void
    ) {
        onFinish(true)
    }
}
