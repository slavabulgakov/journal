import SwiftUI
import CoreData
import Combine

final class TemplateViewModel: BaseViewModel, EntityListener {
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    private let addCustomField: () -> AnyPublisher<CustomFieldsListItem, Never>
    private let onEdited: (TemplateEntity) -> Void
    private let back: (@escaping () -> Void) -> Void
    private let coreData: CoreData
    private(set) var entity: TemplateEntity?
    private var cancellable: AnyCancellable?
    private var context: NSManagedObjectContext { coreData.viewContext }

    init(
        coreData: CoreData,
        entity: TemplateEntity?,
        onEdited: @escaping (TemplateEntity) -> Void,
        back: @escaping (@escaping () -> Void) -> Void,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>
    ) {
        self.coreData = coreData
        title = entity?.title ?? ""
        self.entity = entity
        self.onEdited = onEdited
        self.back = back
        self.addCustomField = addCustomField
        super.init()
        cancellable = coreData.add(listener: self)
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
            let entity = self.entity ?? TemplateEntity.insert(into: context)
            entity.change(title: title, data: try JSONEncoder().encode(fields.map(FieldDTO.init)))
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
            back({
                self.onEdited(entity)
            })
        }
    }
    
    func cancel() {
        back({})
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
    
    func updated(_ entity: TemplateEntity) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        title = entity.title
        loadFields()
    }
    
    func deleted(_ entity: TemplateEntity) {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
