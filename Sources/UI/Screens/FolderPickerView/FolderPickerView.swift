import SwiftUI

struct FolderPickerView: View {
    var coordinator: FolderPickerViewCoordinator
    var contextProvider: ContextProvider

    var body: some View {
        UnderlyingFoldersListView(
            swipeAction: .none,
            headers: makeHeaders(),
            title: "Select a Folder",
            onTap: { coordinator.dismissAndReturn(.folder($0)) },
            contextProvider: contextProvider
        )
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: coordinator.dismiss)
            }
        })
    }

    private func makeHeaders() -> [ListViewHeader] {
        [
            .init(title: "New Folder", systemImage: "folder.badge.plus") {
                Task {
                    guard let folderName = await coordinator.askFolderName() else { return }
                    let viewContext = contextProvider.viewContext
                    let folder = Folder.insert(into: viewContext)
                    folder.change(title: folderName, template: nil)
                    coordinator.dismissAndReturn(.folder(folder))
                }
            },
            .init(title: "Notes") {
                coordinator.dismissAndReturn(.notesFolder)
            }
        ]
    }
}
