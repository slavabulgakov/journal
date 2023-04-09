import SwiftUI
import CoreData

final class NoteViewModel: BaseViewModel {
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    @Published var editing: Bool
    private var entity: NoteEntity?
    private let context: NSManagedObjectContext
    private let templateListItemViewModel: TemplateListItem

    init(context: NSManagedObjectContext, entity: NoteEntity?, templateListItemViewModel: TemplateListItem, editing: Bool) {
        self.context = context
        self.entity = entity
        title = entity?.title ?? ""
        self.templateListItemViewModel = templateListItemViewModel
        self.editing = editing
    }

    func add() {
        fields.append(FieldViewModel(id: UUID(), title: "", kind: .text, value: "", context: context))
    }

    func delete(item: FieldViewModel) {
        fields.removeAll(where: { $0.id == item.id })
    }

    func save() {
        run {
            let data = try JSONEncoder().encode(fields.map(FieldDTO.init))
            let entity = entity ?? NoteEntity(context: context)
            entity.created = self.entity?.created ?? Date()
            entity.data = data
            entity.title = title
            entity.template = templateListItemViewModel.entity
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
            editing = false
        }
    }

    func edit() {
        editing = true
    }

    func loadFields() {
        run {
            let data = try (entity?.data ?? templateListItemViewModel.entity.data).unwrap()
            fields = try JSONDecoder().decode([FieldDTO].self, from: data).map({ FieldViewModel(field: $0, context: context) })
        }
    }
}
