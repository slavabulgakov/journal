import SwiftUI
import CoreData
import Combine

final class FoldersListViewModel: BaseViewModel, ListViewModel {
    struct ShowNotesModel {
        let entity: Folder?
        let shouldCreateNewNote: Bool
    }
    let context: NSManagedObjectContext
    @Published var dataSource: DataSource<Folder>
    private let allNotesRowId = UUID()
    var items: [FolderListItem] {
        [
            FolderListItem(
                id: allNotesRowId,
                title: "All notes",
                tap: { [weak self] in self?.coordinator.showNotes(ShowNotesModel(entity: nil, shouldCreateNewNote: false)) },
                delete: nil,
                edit: nil
            )
        ]
        +
        dataSource.items.map({ entity in
            FolderListItem(
                id: entity.id,
                title: entity.title,
                tap: { [weak self] in self?.coordinator.showNotes(ShowNotesModel(entity: entity, shouldCreateNewNote: false)) },
                delete: { [weak self] in self?.delete(folder: entity) },
                edit: { [weak self] in _ = self?.coordinator.showFolder(entity) }
            )
        })
    }
    var title: String = "Folders"
    private let coordinator: FoldersListViewCoordinator
    private var cancellables = [AnyCancellable]()

    init(context: NSManagedObjectContext, coordinator: FoldersListViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        dataSource = DataSource(context, fetchRequest: Folder.makeDefaultFetchRequest())
        super.init()
        dataSource.objectWillChange.sink { [objectWillChange] _ in
            objectWillChange.send()
        }.store(in: &cancellables)
    }

    func add() {
        coordinator.showFolder(nil).sink(receiveValue: { [coordinator] entity in
            coordinator.showNotes(ShowNotesModel(entity: entity, shouldCreateNewNote: true))
        }).store(in: &cancellables)
    }

    func fetch() {
        run {
            try dataSource.fetch()
            log()
        }
    }

    private func delete(folder: Folder) {
        run {
            context.delete(folder)
            if context.hasChanges {
                try context.save()
                fetch()
            }
        }
    }
}
