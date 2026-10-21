import SwiftUI

struct FolderSettingsView: View {
    @ObservedObject var viewModel: FolderSettingsViewModel
    @FocusState private var focused: Bool

    var body: some View {
        List {
            Section {
                TextField("Folder name", text: $viewModel.folderName)
                    .modifier(ClearButtonModifier(text: $viewModel.folderName, focused: $focused))
                    .focused($focused)
                HStack {
                    Button(viewModel.templateTitle, systemImage: "rectangle.on.rectangle.dashed", action: { viewModel.showTemplatePicker() })
                    if viewModel.isRemoveTemplateButtonShown {
                        Spacer()
                        Button(action: viewModel.removeTemplate, label: { Image(systemName: "delete.left.fill") })
                            .foregroundStyle(.gray)
                            .buttonStyle(.plain)
                    }
                }
            } footer: {
                Text("A note can be assigned as a folder’s template. New notes in that folder are created as a copy of the template, while in folders without a template they are created empty.")
            }
        }
        .navigationTitle("New Folder")
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", systemImage: "checkmark", action: { viewModel.save() })
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.folderName.isEmpty)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", systemImage: "xmark", action: { viewModel.cancel() })
            }
        })
        .onAppear(perform: {
            focused = true
            viewModel.trackSeenEvent()
        })
    }
}
