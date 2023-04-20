import SwiftUI
import CoreData
import Combine

final class FieldViewModel: BaseViewModel, Identifiable {
    struct Value {
        let id = UUID()
        var text: String

        init(text: String) {
            self.text = text
        }
    }
    let context: NSManagedObjectContext
    @Published var kind: KindFull {
        didSet {
            updateNumberOfValuesIfNeeded()
        }
    }
    var id: UUID
    var title: String
    @Published var values: [Value]
    var value: String { values.map(\.text).joined(separator: ", ") }
    var actions: [Action] {
        var actions = [Action]()
        switch kind {
        case .text, .number, .undefined:
            break
        case .custom(let customFieldEntity):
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
        case .text, .number, .custom:
            return .blue
        case .undefined:
            return .red
        }
    }
    var kinds: [KindFull] {
        run {
            let fetchRequest = CustomFieldEntity.fetchRequest()
            let entities = try context.fetch(fetchRequest)
            return [.text, .number] + entities.map(KindFull.custom)
        } ?? []
    }
    private var numberOfValues: Int {
        switch kind {
        case .text, .number, .undefined:
            return 1
        case .custom(let customFieldEntity):
            return nodesNumber(among: customFieldEntity.schemes?.compactMap({ $0 as? SchemeEntity }) ?? [])
        }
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
        self.values = field.values.map(Value.init)
        self.context = context
        self._addCustomField = addCustomField
        self._delete = delete
    }

    init(
        id: UUID,
        title: String,
        kind: KindFull,
        values: [String],
        context: NSManagedObjectContext,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>,
        delete: @escaping (FieldViewModel) -> Void
    ) {
        self.id = id
        self.title = title
        self.kind = kind
        self.values = values.map(Value.init)
        self.context = context
        self._addCustomField = addCustomField
        self._delete = delete
    }

    func delete() {
        _delete(self)
    }

    func addCustomField() {
        cancellable = _addCustomField().sink { [weak self] item in
            self?.kind = .custom(item.entity)
        }
    }

    private func nodesNumber(among schemes: [SchemeEntity]) -> Int {
        run {
            var x = 0
            let regex = try NSRegularExpression(pattern: "<\\d>")
            for scheme in schemes {
                let url = try scheme.url.unwrap()
                x = max(regex.matches(in: url, range: NSRange(location: 0, length: url.count)).count, x)
            }
            return x
        } ?? 1
    }

    private func updateNumberOfValuesIfNeeded() {
        if values.count < numberOfValues {
            values.append(contentsOf: (0 ..< numberOfValues - values.count).map({ _ in Value(text: "") }))
        } else {
            let index = values.lastIndex(where: { !$0.text.isEmpty }) ?? 0
            values.removeLast(values.count - max(numberOfValues, index + 1))
        }
    }
}
