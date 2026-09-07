import UIKit

@MainActor
protocol PremiumLimitWarningCoordinatorProtocol: AnyObject {
    func start(maxNotesCount: Int, activeNotesCount: Int, onFinish: @escaping (Bool) -> Void)
}
