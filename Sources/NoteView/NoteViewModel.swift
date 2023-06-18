import SwiftUI
import CoreData
import Combine

final class NoteViewModel: BaseViewModel, EntityListener {
    enum Mode: Equatable {
        case add(onAdded: (NoteEntity) -> Void, dismiss: (@escaping () -> Void) -> Void)
        case edit
        case view
        
        static func == (lhs: NoteViewModel.Mode, rhs: NoteViewModel.Mode) -> Bool {
            switch (lhs, rhs) {
            case (.view, .view), (.edit, .edit), (.add, .add):
                return true
            default:
                return false
            }
        }
    }
    @Published var fields = [FieldViewModel]()
    @Published var title: String
    @Published var mode: Mode
    private let addCustomField: () -> AnyPublisher<CustomFieldsListItem, Never>
    private let template: TemplateEntity
    private let context: NSManagedObjectContext
    private var note: NoteEntity?
    private var cancellable: AnyCancellable?

    init(
        coreData: CoreData,
        note: NoteEntity?,
        template: TemplateEntity,
        mode: Mode,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>
    ) {
        context = coreData.viewContext
        self.note = note
        title = note?.title ?? ""
        self.template = template
        self.mode = mode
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
            let data = try JSONEncoder().encode(fields.map(FieldDTO.init))
            let note = note ?? NoteEntity.insert(context: context, template: template)
            note.change(title: title, data: data)
            self.note = note
            if context.hasChanges {
                try context.save()
            }
            switch mode {
            case .add(let onAdded, let dismiss):
                dismiss({ onAdded(note) })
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
        case .add(_, let dismiss):
            dismiss({})
        case .edit:
            mode = .view
        case .view:
            assertionFailure()
        }
    }

    func loadFields() {
        run {
            let data = try (note?.data ?? template.data).unwrap()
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
    
    func updated(_ note: NoteEntity) {
        guard note.objectID == self.note?.objectID else { return }
        self.note = note
        title = note.title
        loadFields()
    }
    
    func deleted(_ entity: NoteEntity) {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
