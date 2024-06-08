import SwiftUI

struct DebugPanelView: View, TitleView {
    @ObservedObject var viewModel: DebugPanelViewModel
    let title = "DebugPanelViewModel"

    var body: some View {
        List {
            Toggle("iCloud sync is on", isOn: $viewModel.allowCloudKitSync).disabled(viewModel.isCloudKitSyncDisabledByProcessArgument)
            Toggle("Delete the current db", isOn: $viewModel.shouldRemoveCurrentDB)
            Button("Debug duplication", action: { viewModel.showDebugDuplication() })
        }.toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Apply and close", action: viewModel.applyAndClose)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: { viewModel.cancel() })
            }
        }).errorAlert(error: $viewModel.error)
    }
}

#if DEBUG
#Preview {
    DebugPanelView(viewModel: DebugPanelViewModel(CoreData(), coordinator: DebugPanelViewCoordinatorMock()))
}
#endif
