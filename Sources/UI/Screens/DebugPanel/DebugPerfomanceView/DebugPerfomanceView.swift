#if DEBUG
import SwiftUI

struct DebugPerformanceView: View {
    @ObservedObject var viewModel: DebugPerformanceViewModel

    var body: some View {
        List {
            Section {
                TextInput("max count", text: $viewModel.max)
                TextInput("title prefix", text: $viewModel.titlePrefix)
                Text("Status: \(viewModel.status.rawValue)")
                Button("Generate notes", action: viewModel.generateNotes)
                Button("Generate notes in folder", action: viewModel.generateFolderWithNotes)
                Button("Generate folders", action: viewModel.generateFolders)
                Button("Generate folders with deleted notes", action: viewModel.generateFoldersWithDeletedNotes)
                Button("Generate custom field definitions", action: viewModel.generateCustomFieldDefinitions)
            }
            Section("Change folder title") {
                TextInput("Title", text: $viewModel.folderTitle)
                TextInput("New title", text: $viewModel.newFolderTitle)
                Button("Change", action: viewModel.changeFolderTitle)
            }
        }
        .disabled(viewModel.disablesControls)
    }
}
#endif
