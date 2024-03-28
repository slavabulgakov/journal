import SwiftUI

struct DebugPanelView: View {
    @ObservedObject var viewModel: DebugPanelViewModel
    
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
struct DebugPanelView_Previews: PreviewProvider {
    static var previews: some View {
        DebugPanelView(viewModel: DebugPanelViewModel(CoreData(), coordinator: DebugPanelViewCoordinatorMock()))
    }
}
#endif
