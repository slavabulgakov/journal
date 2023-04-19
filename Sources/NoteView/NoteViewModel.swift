import SwiftUI
import CoreData
import Combine

final class NoteViewModel: BaseViewModel {
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    @Published var editing: Bool
    private let addCustomField: () -> AnyPublisher<CustomFieldsListItem, Never>
    private let context: NSManagedObjectContext
    private let templateListItem: TemplateListItem
    private var entity: NoteEntity?

    init(
        context: NSManagedObjectContext,
        entity: NoteEntity?,
        templateListItem: TemplateListItem,
        editing: Bool,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>
    ) {
        self.context = context
        self.entity = entity
        title = entity?.title ?? ""
        self.templateListItem = templateListItem
        self.editing = editing
        self.addCustomField = addCustomField
    }

    func add() {
        fields.append(FieldViewModel(id: UUID(), title: "", kind: .text, values: [""], context: context, addCustomField: addCustomField, delete: { [weak self] in
            self?.delete(item: $0)
        }))
    }

    private func delete(item: FieldViewModel) {
        fields.removeAll(where: { $0.id == item.id })
    }

    func save() {
        run {
            let data = try JSONEncoder().encode(fields.map(FieldDTO.init))
            let entity = entity ?? NoteEntity(context: context)
            entity.created = self.entity?.created ?? Date()
            entity.data = data
            entity.title = title
            entity.template = templateListItem.entity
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
            let data = try (entity?.data ?? templateListItem.entity.data).unwrap()
            fields = try JSONDecoder()
                .decode([FieldDTO].self, from: data)
                .map({
                    FieldViewModel(
                        field: $0,
                        context: context,
                        addCustomField: addCustomField,
                        delete: { [weak self] in
                            self?.delete(item: $0)
                        }
                    )
                })
        }
    }
}
