import SwiftUI
import CoreData

final class TemplatesListViewModel: ListViewModel {
    @Published var items = [TemplateListItemViewModel]()
    let show: ((TemplateListItemViewModel) -> Void)
    var showTemplate: ((TemplateViewModel) -> Void)
    var isAddButtonVisible: Bool { true }
    var title: String = "TemplatesListViewModel"
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, show: @escaping ((TemplateListItemViewModel) -> Void), showTemplate: @escaping ((TemplateViewModel) -> Void)) {
        self.context = context
        self.show = show
        self.showTemplate = showTemplate
    }

    func add() {
        showTemplate(TemplateViewModel(context: context, entity: nil))
    }

    func fetch() {
        let entities = try! context.fetch(TemplateEntity.fetchRequest())
        items = entities.map({ entity in
            TemplateListItemViewModel(entity: entity)
        })
    }

    func tap(item: TemplateListItemViewModel) {
        show(item)
    }
}
