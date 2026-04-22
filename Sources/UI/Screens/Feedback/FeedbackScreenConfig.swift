import Foundation

struct FeedbackScreenConfig {
    var showShakeToFeedbackToggle: Bool

    init(_ notification: NotificationCenter.Notifications.Element) {
        showShakeToFeedbackToggle = notification.userInfo?["show_shake_to_feedback_toggle"] as? Bool ?? false
    }

    init(showShakeToFeedbackToggle: Bool) {
        self.showShakeToFeedbackToggle = showShakeToFeedbackToggle
    }

    func makeDictionary() -> [String: Any] {
        [
            "show_shake_to_feedback_toggle": showShakeToFeedbackToggle
        ]
    }
}
