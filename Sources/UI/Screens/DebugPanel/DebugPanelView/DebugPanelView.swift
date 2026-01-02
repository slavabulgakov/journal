#if DEBUG
import SwiftUI

struct DebugPanelView: View {
    @ObservedObject var viewModel: DebugPanelViewModel

    var body: some View {
        List {
            Toggle("iCloud sync is on", isOn: $viewModel.allowCloudKitSync).disabled(viewModel.isCloudKitSyncDisabledByProcessArgument)
            Toggle("Delete the current db", isOn: $viewModel.shouldRemoveCurrentDB)
            Button("Debug duplication", action: { viewModel.showDebugDuplication() })
            Button("Debug perfomance", action: viewModel.showDebugPerfomanceView)
            Button("Test error log", action: viewModel.testErrorLog)
            Button("Test debug log", action: viewModel.testDebugLog)
        }.toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Apply and close", action: viewModel.applyAndClose)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: { viewModel.cancel() })
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}

#Preview {
    DebugPanelView(viewModel: DebugPanelViewModel(coordinator: DebugPanelViewCoordinatorMock(), fileManager: JournalFileManager()))
}
#endif
