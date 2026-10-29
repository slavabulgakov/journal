import SwiftUI
import UniformTypeIdentifiers

struct SettingsScreen: View {
    @ObservedObject var viewModel: SettingsScreenViewModel
    private var coordinator: SettingsScreenCoordinator
    @State private var displayHelp = false
    @Environment(\.locale) private var locale
    private var languageName: String {
        let code = locale.language.languageCode?.identifier ?? "en"
        return locale.localizedString(forLanguageCode: code)?.localizedCapitalized ?? code
    }

    init(viewModel: SettingsScreenViewModel, coordinator: SettingsScreenCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
    }

    var body: some View {
        List {
            Section {
                Button(action: coordinator.showCustomFieldDefinitions) {
                    HStack {
                        Label("Fields", systemImage: "list.bullet")
                        Spacer()
                        RowChevronRight()
                    }
                }
                Button(action: coordinator.showCallerIDSettings) {
                    HStack {
                        Label("Caller ID", systemImage: "phone")
                        Spacer()
                        Text(viewModel.callerIDStatusTitle)
                            .foregroundStyle(.secondary)
                        RowChevronRight()
                    }
                }
                Button(action: openSettingsApp) {
                    HStack {
                        Label("Language", systemImage: "globe")
                        Spacer()
                        Text(languageName)
                            .foregroundStyle(.secondary)
                        RowChevronRight()
                    }
                }
            }
            .foregroundStyle(Color(.label))
            Section {
                PremiumSubscriptionButton()
            }
            .foregroundStyle(Color(.label))
            Section {
                Group {
                    HelpButton(displayHelp: $displayHelp)
                    Button("Share your feedback", systemImage: "person.bubble") {
                        NotificationCenter.default.post(
                            name: .feedbackHasActivated,
                            object: nil,
                            userInfo: FeedbackScreenConfig(showShakeToFeedbackToggle: true).makeDictionary()
                        )
                    }
                }
                .foregroundStyle(Color(.label))
            } header: {
                Text("About")
            } footer: {
                Text("App version: \(viewModel.appVersion)")
            }
        }
        .onAppear(perform: viewModel.trackSeenEvent)
        .navigationTitle("Settings")
        .task {
            await viewModel.updateCallerIDStatus()
        }
        .alert(error: $viewModel.error) {}
        .sheet(isPresented: $displayHelp) {
            HelpScreen()
        }
    }
}
