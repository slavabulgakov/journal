import SwiftUI

struct FolderView: View, TitleView {
    @ObservedObject var viewModel: FolderViewModel
    @FocusState private var focused: Bool
    var title: String { viewModel.folderName }

    var body: some View {
        List {
            TextInput("Folder name", text: $viewModel.folderName)
                .focused($focused)
            HStack {
                Button(viewModel.templateName, action: { viewModel.showTemplatePicker() })
                if viewModel.isRemoveTemplateButtonShown {
                    Spacer()
                    Button(action: viewModel.removeTemplate, label: { Image(systemName: "delete.left") }).buttonStyle(.bordered)
                }
            }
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
