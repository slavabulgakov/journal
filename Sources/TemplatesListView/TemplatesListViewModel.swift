import SwiftUI
import CoreData

final class TemplatesListViewModel: BaseViewModel, ListViewModel {
    let showNotes: ((TemplateListItem) -> Void)
    let context: NSManagedObjectContext
    let isFolderList = true
    @Published var items = [TemplateListItem]()
    var editTemplate: ((TemplateListItem?) -> Void)
    var title: String = "TemplatesListViewModel"

    init(context: NSManagedObjectContext,
         showNotes: @escaping ((TemplateListItem) -> Void),
         editTemplate: @escaping ((TemplateListItem?) -> Void)) {
        self.context = context
        self.showNotes = showNotes
        self.editTemplate = editTemplate
    }

    func add() {
        editTemplate(nil)
    }

    func fetch() {
        run {
            let entities = try context.fetch(TemplateEntity.sortedFetchRequest)
            items = entities.map(TemplateListItem.init)
        }
    }

    func tap(item: TemplateListItem) {
        showNotes(item)
    }

    func edit(item: TemplateListItem) {
        editTemplate(item)
    }
}
