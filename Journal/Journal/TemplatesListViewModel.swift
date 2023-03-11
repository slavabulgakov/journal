import SwiftUI
import CoreData

final class TemplatesListViewModel: ListViewModel {
    @Published var items = [TemplateListItemViewModel]()
    let showNotes: ((TemplateListItemViewModel) -> Void)
    var addTemplate: (() -> Void)
    var isAddButtonVisible: Bool { true }
    var title: String = "TemplatesListViewModel"
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, showNotes: @escaping ((TemplateListItemViewModel) -> Void), addTemplate: @escaping (() -> Void)) {
        self.context = context
        self.showNotes = showNotes
        self.addTemplate = addTemplate
    }

    func add() {
        addTemplate()
    }

    func fetch() {
        let entities = try! context.fetch(TemplateEntity.fetchRequest())
        items = entities.map(TemplateListItemViewModel.init)
    }

    func tap(item: TemplateListItemViewModel) {
        showNotes(item)
    }
}
