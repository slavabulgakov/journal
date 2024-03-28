import SwiftUI
import CoreData
import Combine

final class TemplatesListViewModel: BaseViewModel, ListViewModel {
    struct ShowNotesModel {
        let entity: Template
        let shouldCreateNewNote: Bool
    }
    let context: NSManagedObjectContext
    let isFolderList = true
    @Published var dataSource: DataSource<Template, TemplateListItem>
    var items: [TemplateListItem] { dataSource.items }
    var title: String = "Folders"
    private let coordinator: TemplatesListViewCoordinator
    private var cancellables = [AnyCancellable]()
    @Published var selection: NSManagedObjectID?

    init(context: NSManagedObjectContext,
         coordinator: TemplatesListViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        dataSource = DataSource(context: context, fetchRequest: Template.makeSortedUndeletedFetchRequest(), map: TemplateListItem.init)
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

    func tap(item: TemplateListItem) {
        coordinator.showNotes(ShowNotesModel(entity: item.entity, shouldCreateNewNote: false))
    }

    func edit(item: TemplateListItem) {
        _ = coordinator.editTemplate(item)
    }
}
