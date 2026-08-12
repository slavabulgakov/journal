import SwiftUI

@MainActor
protocol ImportContentContainerCoordinator: AnyObject {
    var serviceLocator: ServiceLocator { get }
    var viewController: UIViewController { get }
    var childCoordinators: [AnyObject] { get set }
    func start()
    func showDebugPanel()
    func showFeedbackPrompt()
    func showFeedback()
}

extension ImportContentContainerCoordinator {
    func showDebugPanel() {
        var coordinator: DebugPanelViewCoordinator!
        coordinator = DebugPanelViewCoordinator(serviceLocator: serviceLocator, viewController: viewController, onFinish: { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showFeedbackPrompt() {
        viewController.present(FeedbackPromptScreen.makeViewController(), animated: true)
    }

    func showFeedback() {
        let screenshot = viewController.view.window!.makeSnapshot()
        let analytics: AnalyticsManagerProtocol = serviceLocator.get()
        let feedbackScreen = FeedbackScreen(screenshot: screenshot, showShakeToFeedbackToggle: false, analytics: analytics)
        viewController.present(UIHostingController(rootView: feedbackScreen), animated: true)
    }
}
