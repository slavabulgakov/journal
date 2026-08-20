import UIKit
import SwiftUI

@MainActor
final class FeedbackWindowManager {
    private let windowScene: UIWindowScene
    private let mainWindow: UIWindow
    private var feedbackWindow: UIWindow?
    private let serviceLocator: ServiceLocator
    private var detectMotionShakeTask: Task<Void, Never>?
    private var feedbackHasActivatedTask: Task<Void, Never>?
    private var debugPanelHasActivatedTask: Task<Void, Never>?
    private var destroyFeedbackWindowDelayTask: Task<Void, Never>?
    private var coordinator: DebugPanelViewCoordinator?

    init(windowScene: UIWindowScene, mainWindow: UIWindow, serviceLocator: ServiceLocator) {
        self.mainWindow = mainWindow
        self.windowScene = windowScene
        self.serviceLocator = serviceLocator

        detectMotionShakeTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .detectedMotionShake).map({ _ in }) {
                if UserDefaults.appGroup.bool(forKey: Constants.isShakeToFeedbackEnabled) {
                    self?.showFeedbackPrompt()
                }
            }
        }

        feedbackHasActivatedTask = Task { [weak self] in
            for await config in NotificationCenter.default.notifications(named: .feedbackHasActivated).map(FeedbackScreenConfig.init) {
                self?.showFeedback(showShakeToFeedbackToggle: config.showShakeToFeedbackToggle)
            }
        }

        debugPanelHasActivatedTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .debugPanelHasActivated).map({ _ in }) {
                self?.showDebugPanel()
            }
        }
    }

    deinit {
        detectMotionShakeTask?.cancel()
        feedbackHasActivatedTask?.cancel()
        destroyFeedbackWindowDelayTask?.cancel()
        debugPanelHasActivatedTask?.cancel()
    }

    private func showDebugPanel() {
        let vc = rootViewController()
        coordinator = DebugPanelViewCoordinator(serviceLocator: serviceLocator, viewController: vc, onFinish: { [weak self] _ in
            guard let self else { return }
            self.coordinator = nil
            self.destroyFeedbackWindow()
        })
        coordinator?.start()
    }

    private func showFeedbackPrompt() {
        let feedbackViewController = FeedbackPromptScreen.makeViewController { [weak self] in
            self?.destroyFeedbackWindow()
        }
        present(feedbackViewController)
    }

    private func showFeedback(showShakeToFeedbackToggle: Bool) {
        let screenshot = mainWindow.makeSnapshot()
        let analytics: AnalyticsManagerProtocol = serviceLocator.get()
        let feedbackScreen = FeedbackScreen(screenshot: screenshot, showShakeToFeedbackToggle: showShakeToFeedbackToggle, analytics: analytics)
            .onDisappear { [weak self] in
                self?.destroyFeedbackWindow()
            }
        present(UIHostingController(rootView: feedbackScreen))
    }

    private func present(_ viewController: UIViewController) {
        let vc = rootViewController()
        guard vc.presentedViewController == nil else { return }
        vc.present(viewController, animated: true)
    }

    private func rootViewController() -> UIViewController {
        destroyFeedbackWindowDelayTask?.cancel()
        let vc: UIViewController
        if let rootViewController = feedbackWindow?.rootViewController {
            vc = rootViewController
        } else {
            let w = UIWindow(windowScene: windowScene)
            vc = UIViewController()
            w.rootViewController = vc
            feedbackWindow = w
        }
        feedbackWindow?.windowLevel = .alert
        feedbackWindow?.isHidden = false
        return vc
    }

    private func destroyFeedbackWindow() {
        feedbackWindow?.isHidden = true
        feedbackWindow?.windowLevel = .normal
        destroyFeedbackWindowDelayTask = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: NSEC_PER_SEC * 5)
                self?.feedbackWindow = nil
            } catch is CancellationError {
                return
            } catch let error as JournalError {
                log(error)
            } catch {
                log(.unexpected(originalError: error))
            }
        }
    }
}
