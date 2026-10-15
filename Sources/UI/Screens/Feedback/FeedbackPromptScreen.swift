import SwiftUI
import UIKit

struct FeedbackPromptScreen: View {
    enum Screen {
        case feedback
        case debugPanel
    }
    @AppStorage(Constants.isShakeToFeedbackEnabled, store: .appGroup)
    private var isShakeToFeedbackEnabled = true

    @Environment(\.dismiss) private var dismiss
    @State private var nextScreen: Screen?
#if DEBUG
    private var count = 2
#else
    private var count = 20
#endif
    var onDismiss: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            Text(String(localized: "feedback_prompt_title"))
                .font(.title)
                .padding(.top, 30)
                .onTapGesture(count: count) {
                    nextScreen = .debugPanel
                    dismiss()
                }
            Text(String(localized: "feedback_prompt_message"))
                .fixedSize(horizontal: false, vertical: true)
            Button(action: {
                nextScreen = .feedback
                dismiss()
            }) {
                Text(String(localized: "feedback_prompt_action"))
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 25)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            Divider()
            Toggle(isOn: $isShakeToFeedbackEnabled) {
                Text(String(localized: "shake_feedback_toggle_title"))
                Text(String(localized: "shake_feedback_toggle_hint"))
            }
        }
        .padding(30)
        .onDisappear {
            onDismiss?()
            switch nextScreen {
            case .feedback:
                NotificationCenter.default.post(
                    name: .feedbackHasActivated,
                    object: nil,
                    userInfo: FeedbackScreenConfig(showShakeToFeedbackToggle: false).makeDictionary()
                )
            case .debugPanel:
                NotificationCenter.default.post(name: .debugPanelHasActivated, object: nil)
            case nil: break
            }
        }
    }

    static func makeViewController(onDismiss: (() -> Void)? = nil) -> UIViewController {
        let vc = UIHostingController(rootView: FeedbackPromptScreen(onDismiss: onDismiss))
        vc.modalPresentationStyle = .pageSheet
        vc.sizingOptions = [.preferredContentSize]
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [
                .custom(identifier: .init("content")) { context in
                    max(250, vc.preferredContentSize.height)
                }
            ]
            vc.sheetPresentationController?.animateChanges {
                vc.sheetPresentationController?.invalidateDetents()
            }
        }
        return vc
    }
}

#if DEBUG
#Preview {
    FeedbackPromptScreen()
}
#endif
