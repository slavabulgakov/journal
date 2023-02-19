import SwiftUI
import CoreData

final class TemplatesListViewModel: ListViewModel {
    @Published var items = [TemplateViewModel]()
    let show: ((TemplateViewModel) -> Void)
    var showTemplate: ((TemplateViewModel) -> Void)
    var isAddButtonVisible: Bool { true }
    var title: String = "TemplatesListViewModel"
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, show: @escaping ((TemplateViewModel) -> Void), showTemplate: @escaping ((TemplateViewModel) -> Void)) {
        self.context = context
        self.show = show
        self.showTemplate = showTemplate
    }

    func add() {
        let entity = TemplateEntity(context: context)
        showTemplate(TemplateViewModel(context: context, entity: entity))
    }

    func fetch() {
        let entities = try! context.fetch(TemplateEntity.fetchRequest())
        items = entities.map({ entity in
            TemplateViewModel(context: context, entity: entity)
        })
    }

    func tap(item: TemplateViewModel) {
        show(item)
    }
}
