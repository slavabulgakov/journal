final class BypassPremiumLimitWarningCoordinator: PremiumLimitWarningCoordinatorProtocol {
    func start(maxNotesCount: Int, activeNotesCount: Int, onFinish: @escaping (Bool) -> Void) {
        onFinish(true)
    }
}
