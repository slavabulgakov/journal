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
            VStack(alignment: .leading) {
                Toggle("Amplitude is disabled", isOn: $viewModel.isAmplitudeDisabled)
                Text("Restart the app to apply the change")
                    .foregroundStyle(Color.secondary)
                    .font(.caption)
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
        .errorAlert(error: $viewModel.error)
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
