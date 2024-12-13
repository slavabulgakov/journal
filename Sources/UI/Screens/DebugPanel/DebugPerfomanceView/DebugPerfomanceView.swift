#if DEBUG
import SwiftUI

struct DebugPerfomanceView: View {
    @ObservedObject var viewModel: DebugPerfomanceViewModel

    var body: some View {
        List {
            TextInput("max count", text: $viewModel.max)
            TextInput("title prefix", text: $viewModel.titlePrefix)
            Text("Status: \(viewModel.status)")
            Button("Generate notes", action: viewModel.generateNotes)
            Button("Generate notes in folder", action: viewModel.generateFolderWithNotes)
            Button("Generate folders", action: viewModel.generateFolders)
        }
        .disabled(viewModel.disablesControls)
    }
}
#endif
