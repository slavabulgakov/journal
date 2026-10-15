import SwiftUI
import Combine
import Sentry

struct FeedbackScreen: View {
    enum Field: Hashable {
        case name
        case email
        case report
    }
    @Environment(\.dismiss) private var dismiss
    @State var report = ""
    @State var name = ""
    @State var email = ""
    @State var takeScreenshot = false
    @AppStorage(Constants.isShakeToFeedbackEnabled, store: .appGroup)
    private var isShakeToFeedbackEnabled = true
    @FocusState var focusedField: Field?
    var maxReportLength = 2000
    var screenshot: UIImage
    var showShakeToFeedbackToggle: Bool
    var analytics: AnalyticsManagerProtocol?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading) {
                    makeFieldHeader("feedback_name_field")
                    TextField(String(localized: "feedback_name_placeholder"), text: $name)
                        .textInputAutocapitalization(.words)
                        .disableAutocorrection(true)
                        .padding()
                        .roundedGrayBackground()
                        .padding(.bottom, 16)
                        .focused($focusedField, equals: .name)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .email }
                    makeFieldHeader("feedback_email_field")
                    TextField("", text: $email, prompt: Text(verbatim: String(localized: "feedback_email_placeholder")))
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .padding()
                        .roundedGrayBackground()
                        .padding(.bottom, 16)
                        .focused($focusedField, equals: .email)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .report }
                    makeFieldHeader("feedback_report_field")
                    VStack(alignment: .trailing) {
                        TextEditor(text: $report)
                            .focused($focusedField, equals: .report)
                            .onReceive(Just(report)) { _ in limitText(maxReportLength) }
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 100)
                            .overlay(alignment: .topLeading) {
                                if report.isEmpty {
                                    Text(String(localized: "feedback_report_placeholder"))
                                        .offset(x: 7, y: 7)
                                        .foregroundColor(Color(.systemGray2))
                                        .allowsHitTesting(false)
                                }
                            }
                        Text("\(report.count) / \(maxReportLength)")
                            .foregroundStyle(Color(.systemGray2))
                    }
                    .padding(8)
                    .roundedGrayBackground()
                    Divider()
                    Toggle(String(localized: "feedback_include_screenshot_toggle"), isOn: $takeScreenshot)
                    if takeScreenshot {
                        Image(uiImage: screenshot)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .frame(maxHeight: 350, alignment: .leading)
                    }
                    if showShakeToFeedbackToggle {
                        Divider()
                        Toggle(isOn: $isShakeToFeedbackEnabled) {
                            Text(String(localized: "shake_feedback_toggle_title"))
                            Text(String(localized: "shake_feedback_toggle_hint"))
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(String(localized: "feedback_screen_title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "cancel_button"), systemImage: "xmark", action: { dismiss() })
                }
                ToolbarItem(placement: .automatic) {
                    Button(String(localized: "send_button"), action: { send() })
                        .buttonStyle(.borderedProminent)
                        .disabled(report.isEmpty)
                }
            }
        }
        .onAppear {
            analytics?.track(FeedbackTracking.screen)
        }
    }

    private func makeFieldHeader(_ text: LocalizedStringKey) -> some View {
        Text(text).font(.headline)
    }

    private func limitText(_ upper: Int) {
        if report.count > upper {
            report = String(report.prefix(upper))
        }
    }

    private func send() {
        var attachments = [Sentry.Attachment]()
        if takeScreenshot, let data = screenshot.jpegData(compressionQuality: 0.8) {
            attachments.append(.init(data: data, filename: "screenshot.jpg"))
        }
        let feedback = SentryFeedback(
            message: report,
            name: name,
            email: email,
            attachments: attachments)
        SentrySDK.capture(feedback: feedback)
        analytics?.track(FeedbackTracking.Event.sent)
        dismiss()
    }
}

private extension View {
    func roundedGrayBackground() -> some View {
        background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.inputBackground)
        )
    }
}

#if DEBUG
#Preview {
    FeedbackScreen(screenshot: UIImage(systemName: "star.fill")!, showShakeToFeedbackToggle: true)
}
#endif
