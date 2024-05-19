import SwiftUI
import CoreData
import Combine

final class FoldersListViewModel: BaseViewModel, ListViewModel {
    struct ShowNotesModel {
        let entity: Folder
        let shouldCreateNewNote: Bool
    }
    let context: NSManagedObjectContext
    let isFolderList = true
    @Published var dataSource: DataSource<Folder, FolderListItem>
    var items: [FolderListItem] { dataSource.items }
    var title: String = "Folders"
    private let coordinator: FoldersListViewCoordinator
    private var cancellables = [AnyCancellable]()

    init(context: NSManagedObjectContext, coordinator: FoldersListViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        dataSource = DataSource(context: context, fetchRequest: Folder.makeDefaultFetchRequest(), map: FolderListItem.init)
        super.init()
        dataSource.objectWillChange.sink { [objectWillChange] _ in
            objectWillChange.send()
        }.store(in: &cancellables)
    }

    func add() {
        coordinator.editTemplate(nil).sink(receiveValue: { [coordinator] entity in
            coordinator.showNotes(ShowNotesModel(entity: entity, shouldCreateNewNote: true))
        }).store(in: &cancellables)
    }

    func fetch() {
        run {
            try dataSource.fetch()
            log()
        }
    }

    func tap(item: FolderListItem) {
        coordinator.showNotes(ShowNotesModel(entity: item.entity, shouldCreateNewNote: false))
    }

    func edit(item: FolderListItem) {
        _ = coordinator.editTemplate(item)
    }
}
