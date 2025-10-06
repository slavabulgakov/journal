import SwiftUI
import CoreData
import Combine

final class FoldersListViewModel: BaseViewModel, ListViewModel {
    let viewContext: NSManagedObjectContext
    var title: String = "Folders"
    var headers: [ListViewHeader] {
        [
            .init(title: "All notes") {
                self.coordinator.showAllNotes()
            },
            .init(title: "Notes") {
                self.coordinator.showNotesFolder()
            },
        ]
    }
    let coordinator: FoldersListViewCoordinator

    init(coordinator: FoldersListViewCoordinator, contextProvider: ContextProvider) {
        viewContext = contextProvider.viewContext
        self.coordinator = coordinator
        super.init()
    }

    func tap(_ folder: Folder) {
        coordinator.showNotes(for: folder)
    }

    func delete(_ folder: Folder) {
        run { () throws(JournalError) in
            viewContext.delete(folder)
            try viewContext.journal.saveIfNeeded()
        }
    }

    func makeFetchRequest() -> NSFetchRequest<Folder> {
        Folder.makeDefaultFetchRequest()
    }

    func dismiss() {
        coordinator.dismiss()
    }

    func add() {
        coordinator.showFolder(nil) { [coordinator] folder in
            coordinator.showNotes(for: folder)
        }
    }
}
