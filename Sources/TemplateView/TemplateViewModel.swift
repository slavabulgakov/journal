import SwiftUI
import CoreData

final class TemplateViewModel: BaseViewModel {
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    private(set) var entity: TemplateEntity?
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, entity: TemplateEntity?) {
        self.context = context
        title = entity?.title ?? ""
        self.entity = entity
    }

    func add() {
        fields.append(FieldViewModel(id: UUID(), title: "", kind: .text, value: "", context: context))
    }

    func save() {
        run {
            let entity = self.entity ?? TemplateEntity(context: context)
            entity.created = Date()
            entity.data = try JSONEncoder().encode(fields.map(FieldDTO.init))
            entity.title = title
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
        }
    }

    func loadFields() {
        guard let data = entity?.data else { return }
        run {
            fields = try JSONDecoder().decode([FieldDTO].self, from: data).map({ try FieldViewModel(field: $0, context: context) })
        }
    }
}
