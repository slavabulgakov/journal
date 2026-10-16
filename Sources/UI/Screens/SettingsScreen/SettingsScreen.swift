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
                        Text(String(localized: .fieldsTitle))
                        Spacer()
                        RowChevronRight()
                    }
                }
                Button(action: coordinator.showCallerIDSettings) {
                    HStack {
                        Text(String(localized: .callerIdRowTitle))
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
                    Button(String(localized: .shareFeedbackButton), systemImage: "person.bubble") {
                        NotificationCenter.default.post(
                            name: .feedbackHasActivated,
                            object: nil,
                            userInfo: FeedbackScreenConfig(showShakeToFeedbackToggle: true).makeDictionary()
                        )
                    }
                }
                .foregroundStyle(Color(.label))
            } header: {
                Text(String(localized: .aboutSectionTitle))
            } footer: {
                Text(String(format: String(localized: .appVersionFormat), viewModel.appVersion))
            }
        }
        .onAppear(perform: viewModel.trackSeenEvent)
        .navigationTitle(String(localized: .settingsNavigationTitle))
        .task {
            await viewModel.updateCallerIDStatus()
        }
        .errorAlert(error: $viewModel.error)
        .sheet(isPresented: $displayHelp) {
            HelpScreen()
        }
    }
}
