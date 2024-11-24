import SwiftUI

struct DebugPerfomanceView: View {
    @ObservedObject var viewModel: DebugPerfomanceViewModel

    var body: some View {
        VStack {
            TextInput("max count", text: $viewModel.max)
            TextInput("title prefix", text: $viewModel.titlePrefix)
            Text("Status: \(viewModel.status)")
            Button("Generate notes", action: { viewModel.generateNotes(in: nil) })
            Button("Generate notes in folder", action: viewModel.generateFolderWithNotes)
        }
        .padding()
        .disabled(viewModel.disablesControls)
    }
}
