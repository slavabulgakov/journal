import SwiftUI

struct FolderView: View {
    @ObservedObject var viewModel: FolderViewModel
    @FocusState private var focused: Bool

    var body: some View {
        List {
            TextInput("Folder name", text: $viewModel.folderName)
                .focused($focused)
            Button(viewModel.templateName, action: { viewModel.showTemplatePicker() })
        }
        .navigationTitle("FolderView")
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", action: { viewModel.save() })
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: { viewModel.cancel() })
            }
        })
        .onAppear(perform: {
            focused = true
        })
    }
}
