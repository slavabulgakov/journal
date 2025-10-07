import SwiftUI
import CoreData
import Combine

final class FolderPickerViewModel: BaseViewModel, ListViewModel {
    let viewContext: NSManagedObjectContext
    var title: String = "Select a Folder"
    var headers: [ListViewHeader] {
        [
            .init(title: "New Folder", systemImage: "folder.badge.plus") { [weak self] in
                Task {
                    guard let self, let folderName = await self.coordinator.askFolderName() else { return }
                    let folder = Folder.insert(into: self.viewContext)
                    folder.change(title: folderName, template: nil)
                    self.coordinator.dismissAndReturn(.folder(folder))
                }
            },
            .init(title: "Notes") { [weak self] in
                self?.coordinator.dismissAndReturn(.notesFolder)
            }
        ]
    }
    let coordinator: FolderPickerViewCoordinator
    var swipeAction: ListViewSwipeAction<Folder> = .none

    init(coordinator: FolderPickerViewCoordinator, contextProvider: ContextProvider) {
        viewContext = contextProvider.viewContext
        self.coordinator = coordinator
        super.init()
    }

    func tap(_ folder: Folder) {
        coordinator.dismissAndReturn(.folder(folder))
    }

    func delete(_ folder: Folder) {}

    func makeFetchRequest() -> NSFetchRequest<Folder> {
        Folder.makeDefaultFetchRequest()
    }

    func dismiss() {
        coordinator.dismiss()
    }
}
