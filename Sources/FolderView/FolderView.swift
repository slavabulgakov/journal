import SwiftUI

struct FolderView: View {
    @ObservedObject var viewModel: FolderViewModel

    var body: some View {
        List {
            TextInput("Folder name", text: $viewModel.folderName)
                .navigationTitle("FolderView")
                .toolbar(content: {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Save", action: { viewModel.save() })
                    }
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel", action: { viewModel.cancel() })
                    }
                })
        }
    }
}
