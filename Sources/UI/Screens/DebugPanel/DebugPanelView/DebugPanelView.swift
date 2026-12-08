import SwiftUI

struct DebugPanelView: View {
    @ObservedObject var viewModel: DebugPanelViewModel

    var body: some View {
        List {
#if DEBUG
            Toggle("iCloud sync is on", isOn: $viewModel.allowCloudKitSync).disabled(viewModel.isCloudKitSyncDisabledByProcessArgument)
            Toggle("Delete the current db", isOn: $viewModel.shouldRemoveCurrentDB)
            Button("Debug duplication", action: { viewModel.showDebugDuplication() })
            Button("Debug performance", action: viewModel.showDebugPerformanceView)
#endif
            Button("Test error log", action: viewModel.sendTestErrorLog)
            Button("Test debug log", action: viewModel.sendTestDebugLog)
            Toggle("Always show onboarding", isOn: $viewModel.alwaysShowOnboarding)
            ShareLink(item: viewModel.makeDBDirectoryURL()) {
                Text("Share database folder")
            }
            VStack(alignment: .leading) {
                Toggle(isOn: $viewModel.isAmplitudeDisabled) {
                    Text("Amplitude is disabled")
                    Text("Restart the app to apply the change")
                }
            }
        }.toolbar(content: {
#if DEBUG
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Apply and close", action: viewModel.applyAndClose)
            }
#endif
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Close", systemImage: "xmark", action: { viewModel.close() })
            }
        })
        .alert(error: $viewModel.error) {}
        .alert(
            "Test log is sent",
            isPresented: $viewModel.isLogAlertShown,
            actions: { Button("Close", action: {}) },
            message: {  Text(viewModel.logAlertMessage) }
        )
    }
}

#if DEBUG
final class DebugPanelViewCoordinatorMock: DebugPanelViewCoordinatorProtocol {
    func showDebugDuplicationView() {}
    func showDebugPerformanceView() {}
    func dismiss() {}
}

#Preview {
    DebugPanelView(viewModel: DebugPanelViewModel(coordinator: DebugPanelViewCoordinatorMock(), fileManager: JournalFileManager()))
}
#endif
