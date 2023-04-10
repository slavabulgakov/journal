import SwiftUI
import CoreData
import Combine

final class FieldViewModel: BaseViewModel, Identifiable {
    let context: NSManagedObjectContext
    @Published var kind: KindFull
    var id: UUID
    var title: String
    var value: String
    var actions: [Action] {
        var actions = [Action]()
        switch kind {
        case .text, .number, .undefined:
            break
        case .scheme(let customFieldEntity):
            let x = customFieldEntity
                .schemes?
                .compactMap({ $0 as? SchemeEntity })
                .enumerated()
                .map(URLSchemeAction.init) ?? []
            actions.append(contentsOf: x)
        }
        actions.append(CopyAction(id: actions.count))
        return actions
    }
    var color: Color {
        switch kind {
        case .text, .number, .scheme:
            return .blue
        case .undefined:
            return .red
        }
    }
    var kinds: [KindFull] {
        run {
            let fetchRequest = CustomFieldEntity.fetchRequest()
            let entities = try context.fetch(fetchRequest)
            return [.text, .number] + entities.map(KindFull.scheme)
        } ?? []
    }
    private let _delete: (FieldViewModel) -> Void
    private let _addCustomField: () -> AnyPublisher<CustomFieldsListItem, Never>
    private var cancellable: AnyCancellable?

    init(
        field: FieldDTO,
        context: NSManagedObjectContext,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>,
        delete: @escaping (FieldViewModel) -> Void
    ) {
        self.id = field.id
        self.title = field.title
        self.kind = KindFull(field.kind, context: context)
        self.value = field.value
        self.context = context
        self._addCustomField = addCustomField
        self._delete = delete
    }

    init(
        id: UUID,
        title: String,
        kind: KindFull,
        value: String,
        context: NSManagedObjectContext,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>,
        delete: @escaping (FieldViewModel) -> Void
    ) {
        self.id = id
        self.title = title
        self.kind = kind
        self.value = value
        self.context = context
        self._addCustomField = addCustomField
        self._delete = delete
    }

    func delete() {
        _delete(self)
    }

    func addCustomField() {
        cancellable = _addCustomField().sink { [weak self] item in
            self?.kind = .scheme(item.entity)
        }
    }
}
