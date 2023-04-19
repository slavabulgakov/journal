import SwiftUI
import CoreData
import Combine

final class TemplateViewModel: BaseViewModel {
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    private let addCustomField: () -> AnyPublisher<CustomFieldsListItem, Never>
    private let context: NSManagedObjectContext
    private let back: () -> Void
    private(set) var entity: TemplateEntity?

    init(
        context: NSManagedObjectContext,
        entity: TemplateEntity?,
        back: @escaping () -> Void,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>
    ) {
        self.context = context
        title = entity?.title ?? ""
        self.entity = entity
        self.back = back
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
            let entity = self.entity ?? TemplateEntity(context: context)
            entity.created = Date()
            entity.data = try JSONEncoder().encode(fields.map(FieldDTO.init))
            entity.title = title
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
            back()
        }
    }

    func loadFields() {
        guard let data = entity?.data else { return }
        run {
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
