import SwiftUI
import CoreData
import Combine

final class FoldersListViewModel: BaseViewModel, NewListViewModel {
    let context: NSManagedObjectContext
    var title: String = "Folders"
    var header: NewListViewHeader? {
        .init(title: "All notes") {
            self.coordinator.showNotes(for: nil)
        }
    }
    private let coordinator: FoldersListViewCoordinator

    init(_ context: NSManagedObjectContext, coordinator: FoldersListViewCoordinator) {
        self.context = context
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
        run {
            context.delete(folder)
            if context.hasChanges {
                try context.save()
            }
        }
    }

    func makeFetchRequest() -> NSFetchRequest<Folder> {
        Folder.makeDefaultFetchRequest()
    }
}
