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
                    makeFieldHeader("Name")
                    TextField("Your name", text: $name)
                        .textInputAutocapitalization(.words)
                        .disableAutocorrection(true)
                        .padding()
                        .roundedGrayBackground()
                        .padding(.bottom, 16)
                        .focused($focusedField, equals: .name)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .email }
                    makeFieldHeader("Email")
                    TextField("", text: $email, prompt: Text(verbatim: "your.email@example.org"))
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .padding()
                        .roundedGrayBackground()
                        .padding(.bottom, 16)
                        .focused($focusedField, equals: .email)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .report }
                    makeFieldHeader("What would you like to share? (Required)")
                    VStack(alignment: .trailing) {
                        TextEditor(text: $report)
                            .focused($focusedField, equals: .report)
                            .onReceive(Just(report)) { _ in limitText(maxReportLength) }
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 100)
                            .overlay(alignment: .topLeading) {
                                if report.isEmpty {
                                    Text("Ask a question, report an issue, or share an idea or suggestion")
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
                    Toggle("Include screenshot in feedback", isOn: $takeScreenshot)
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
                            Text("Shake iPhone to send feedback")
                            Text("Toggle off to disable")
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Share your feedback")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark", action: { dismiss() })
                }
                ToolbarItem(placement: .automatic) {
                    Button("Send", action: { send() })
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
