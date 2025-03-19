import SwiftUI
import CoreData
import Combine

final class FoldersListViewModel: BaseViewModel, ListViewModel {
    let viewContext: NSManagedObjectContext
    var title: String = "Folders"
    var swipeAction: ListViewSwipeAction<Folder>? {
        .init(title: "Edit", systemImage: "pencil", action: { folder in
            self.coordinator.showFolder(folder, onFinish: { _ in })
        })
    }
    var header: ListViewHeader? {
        .init(title: "All notes") {
            self.coordinator.showAllNotes()
        }
    }
    private let coordinator: FoldersListViewCoordinator

    init(coordinator: FoldersListViewCoordinator, contextProvider: ContextProvider) {
        self.viewContext = contextProvider.viewContext
        self.coordinator = coordinator
        super.init()
    }

    func add() {
        coordinator.showFolder(nil) { [coordinator] folder in
            coordinator.showNotes(for: folder)
        }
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
}
