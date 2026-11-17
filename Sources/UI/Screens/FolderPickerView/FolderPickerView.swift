import SwiftUI

struct FolderPickerView: View {
    var coordinator: FolderPickerViewCoordinator
    var contextProvider: ContextProvider

    var body: some View {
        FoldersListView(
            swipeAction: .none,
            headers: makeHeaders(),
            footers: [],
            onTap: { coordinator.dismissAndReturn(.folder($0)) },
            contextProvider: contextProvider
        )
        .toolbar(content: {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close", systemImage: "xmark", action: coordinator.dismiss)
            }
        })
        .navigationTitle("Select a Folder")
    }

    private func makeHeaders() -> [ListViewSupplementaryItem] {
        [
            .init(id: "newFolder", title: "New Folder", systemImage: "folder.badge.plus", color: .accentColor) {
                Task {
                    guard let folderName = await coordinator.askFolderName() else { return }
                    let viewContext = contextProvider.viewContext
                    let folder = Folder.insert(into: viewContext)
                    folder.change(title: folderName, template: nil)
                    coordinator.dismissAndReturn(.folder(folder))
                }
            },
            .makeFolderHeader(id: "notes", title: "Notes") {
                coordinator.dismissAndReturn(.notesFolder)
            }
        ]
    }
}
