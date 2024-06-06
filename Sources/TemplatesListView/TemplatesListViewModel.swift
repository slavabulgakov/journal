import SwiftUI
import CoreData

final class TemplatesListViewModel: BaseViewModel, ListViewModel {
    struct ShowNotesModel {
        let entity: Template
        let shouldCreateNewNote: Bool
    }
    let context: NSManagedObjectContext
    let isFolderList = true
    private let dataSource: DataSource<Template>
    @Published var items = [TemplateListItem]()
    var title: String = "Templates"
    private let coordinator: TemplatesListViewCoordinator

    init(context: NSManagedObjectContext,
         coordinator: TemplatesListViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        dataSource = DataSource(context, fetchRequest: Template.makeDefaultFetchRequest())
        super.init()
        dataSource.mapPublishedItems({ TemplateListItem($0, coordinator: coordinator) }).assign(to: &$items)
    }

    func add() {
        coordinator.editTemplate(nil) { [coordinator] entity in
            coordinator.showNotes(ShowNotesModel(entity: entity, shouldCreateNewNote: true))
        }
    }

    func fetch() {
        run {
            try dataSource.fetch()
            log()
        }
    }
}

@MainActor
private extension TemplatesListViewModel.TemplateListItem {
    convenience init(_ entity: Template, coordinator: TemplatesListViewCoordinator) {
        self.init(
            id: entity.id,
            title: entity.title,
            tap: { coordinator.showNotes(TemplatesListViewModel.ShowNotesModel(entity: entity, shouldCreateNewNote: false)) },
            edit: { _ = coordinator.editTemplate(entity, onFinish: { _ in }) }
        )
    }
}
