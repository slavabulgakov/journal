import SwiftUI
import CoreData

final class TemplatesListViewModel: BaseViewModel, ListViewModel {
    let showNotes: ((TemplateListItem) -> Void)
    let context: NSManagedObjectContext
    let isFolderList = true
    @Published var items = [TemplateListItem]()
    var editTemplate: ((TemplateListItem?) -> Void)
    var title: String = "TemplatesListViewModel"
    private let fetchedResultsController: NSFetchedResultsController<TemplateEntity>

    init(context: NSManagedObjectContext,
         showNotes: @escaping ((TemplateListItem) -> Void),
         editTemplate: @escaping ((TemplateListItem?) -> Void)) {
        self.context = context
        self.showNotes = showNotes
        self.editTemplate = editTemplate
        fetchedResultsController = NSFetchedResultsController(
            fetchRequest: TemplateEntity.sortedFetchRequest,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        super.init()
        fetchedResultsController.delegate = self
    }

    func add() {
        editTemplate(nil)
    }

    func fetch() {
        run {
            try fetchedResultsController.performFetch()
            let entities = fetchedResultsController.fetchedObjects ?? []
            items = entities.map(TemplateListItem.init)
            log()
        }
    }

    func tap(item: TemplateListItem) {
        showNotes(item)
    }

    func edit(item: TemplateListItem) {
        editTemplate(item)
    }
}

extension TemplatesListViewModel: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        guard let entities = controller.fetchedObjects as? [TemplateEntity] else { return }
        items = entities.map(TemplateListItem.init)
    }
}
