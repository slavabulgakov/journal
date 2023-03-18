import SwiftUI
import CoreData

final class TemplatesListViewModel: ListViewModel {
    @Published var items = [TemplateListItem]()
    let showNotes: ((TemplateListItem) -> Void)
    var addTemplate: (() -> Void)
    var isAddButtonVisible: Bool { true }
    var title: String = "TemplatesListViewModel"
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, showNotes: @escaping ((TemplateListItem) -> Void), addTemplate: @escaping (() -> Void)) {
        self.context = context
        self.showNotes = showNotes
        self.addTemplate = addTemplate
    }

    func add() {
        addTemplate()
    }

    func fetch() throws {
        let entities = try context.fetch(TemplateEntity.fetchRequest())
        items = entities.map(TemplateListItem.init)
    }

    func tap(item: TemplateListItem) {
        showNotes(item)
    }
}
