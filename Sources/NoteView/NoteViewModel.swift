import SwiftUI
import CoreData
import Combine

final class NoteViewModel: BaseViewModel, EntityListener {
    enum Mode {
        case add
        case edit
        case view
    }
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    @Published var mode: Mode
    private let addCustomField: () -> AnyPublisher<CustomFieldsListItem, Never>
    private let close: () -> Void
    private let coreData: CoreData
    private let template: TemplateEntity
    private var context: NSManagedObjectContext { coreData.viewContext }
    private var entity: NoteEntity?
    private var cancellable: AnyCancellable?

    init(
        coreData: CoreData,
        entity: NoteEntity?,
        template: TemplateEntity,
        mode: Mode,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>,
        close: @escaping () -> Void
    ) {
        self.coreData = coreData
        self.entity = entity
        title = entity?.title ?? ""
        self.template = template
        self.mode = mode
        self.addCustomField = addCustomField
        self.close = close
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
            let data = try JSONEncoder().encode(fields.map(FieldDTO.init))
            let entity = entity ?? NoteEntity.insert(context: context, template: template)
            entity.change(title: title, data: data)
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
            if mode == .add {
                close()
            }
            switch mode {
            case .add:
                close()
            case .edit:
                mode = .view
            case .view:
                assertionFailure()
            }
        }
    }

    func edit() {
        mode = .edit
    }
    
    func cancel() {
        switch mode {
        case .add:
            close()
        case .edit:
            mode = .view
        case .view:
            assertionFailure()
        }
    }

    func loadFields() {
        run {
            let data = try (entity?.data ?? template.data).unwrap()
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
    
    func updated(_ entity: NoteEntity) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        title = entity.title
        loadFields()
    }
    
    func deleted(_ entity: NoteEntity) {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
