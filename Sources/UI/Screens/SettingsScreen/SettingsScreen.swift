import SwiftUI
import UniformTypeIdentifiers

struct SettingsScreen: View {
    @ObservedObject var viewModel: SettingsScreenViewModel
    private var coordinator: SettingsScreenCoordinator
    @State private var displayHelp = false

    init(viewModel: SettingsScreenViewModel, coordinator: SettingsScreenCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
    }

    var body: some View {
        List {
            Section {
                Button(action: coordinator.showCustomFieldDefinitions) {
                    HStack {
                        Text("fields_title")
                        Spacer()
                        RowChevronRight()
                    }
                }
                Button(action: coordinator.showCallerIDSettings) {
                    HStack {
                        Text("caller_id_row_title")
                        Spacer()
                        Text(viewModel.callerIDStatusTitle)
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
                    Button("share_feedback_button", systemImage: "person.bubble") {
                        NotificationCenter.default.post(
                            name: .feedbackHasActivated,
                            object: nil,
                            userInfo: FeedbackScreenConfig(showShakeToFeedbackToggle: true).makeDictionary()
                        )
                    }
                }
                .foregroundStyle(Color(.label))
            } header: {
                Text("about_section_title")
            } footer: {
                Text(String(format: String(localized: "app_version_format"), viewModel.appVersion))
            }
        }
        .onAppear(perform: viewModel.trackSeenEvent)
        .navigationTitle("settings_navigation_title")
        .task {
            await viewModel.updateCallerIDStatus()
        }
        .errorAlert(error: $viewModel.error)
        .sheet(isPresented: $displayHelp) {
            HelpScreen()
        }
    }
}
