import SwiftUI
import CoreData

final class NotesListViewModel: BaseViewModel, ListViewModel {
    let context: NSManagedObjectContext
    @Published var items = [NoteListItem]()
    var show: ((NoteListItem?) -> Void)
    var title: String = "NotesListViewModel"
    private let templateListItem: TemplateListItem
    private let fetchedResultsController: NSFetchedResultsController<NoteEntity>

    init(context: NSManagedObjectContext, templateListItem: TemplateListItem, show: @escaping ((NoteListItem?) -> Void)) {
        self.context = context
        self.templateListItem = templateListItem
        self.show = show
        let request = NoteEntity.sortedFetchRequest
        request.predicate = NSPredicate(format: "%K == %@", #keyPath(NoteEntity.template), templateListItem.entity)
        fetchedResultsController = NSFetchedResultsController(
            fetchRequest: request,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        super.init()
        fetchedResultsController.delegate = self
    }

    func add() {
        show(nil)
    }

    func fetch() {
        log()
        run {
            try fetchedResultsController.performFetch()
            let entities = fetchedResultsController.fetchedObjects ?? []
            items = entities.map(NoteListItem.init)
        }
    }

    func tap(item: NoteListItem) {
        show(item)
    }

    func edit(item: NoteListItem) {
    }
}

extension NotesListViewModel: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        guard let entities = controller.fetchedObjects as? [NoteEntity] else { return }
        items = entities.map(NoteListItem.init)
    }
}
