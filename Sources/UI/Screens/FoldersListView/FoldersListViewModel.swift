import SwiftUI
import CoreData
import Combine

final class FoldersListViewModel: BaseViewModel, NewListViewModel {
    struct ShowNotesModel {
        let entity: Folder?
        let shouldCreateNewNote: Bool
    }
    let context: NSManagedObjectContext
    @Published var fetchLimit = 1000
    @Published var hasFetchLimitReached = false
    var title: String = "Folders"
    var fetchRequest: NSFetchRequest<Folder> {
        let request = Folder.makeDefaultFetchRequest()
        request.includesPropertyValues = false
        request.fetchLimit = fetchLimit
        return request
    }

    var header: NewListViewHeader? {
        .init(title: "All notes") {
            self.coordinator.showNotes(ShowNotesModel(entity: nil, shouldCreateNewNote: false))
        }
    }
    private let coordinator: FoldersListViewCoordinator
    private var cancellables = [AnyCancellable]()

    init(_ context: NSManagedObjectContext, coordinator: FoldersListViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        super.init()
    }

    func add() {
        coordinator.showFolder(nil) { [coordinator] entity in
            coordinator.showNotes(ShowNotesModel(entity: entity, shouldCreateNewNote: true))
        }
    }

    func tap(_ folder: Folder) {
        coordinator.showNotes(ShowNotesModel(entity: folder, shouldCreateNewNote: false))
    }

    func delete(_ folder: Folder) {
        run {
            context.delete(folder)
            if context.hasChanges {
                try context.save()
            }
        }
    }
}
