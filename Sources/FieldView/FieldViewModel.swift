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
    @Published var kind: FullKind {
        didSet {
            updateNumberOfValuesIfNeeded()
        }
    }
    @Published var title: String
    @Published var values = [Value]()
    @Published var text: String = ""
    @Published var attachment: Attachment?
    var id: UUID
    var value: String {
        guard !isEmpty else { return "Empty" }
        switch kind {
        case .text, .number, .note:
            return text
        case .custom:
            return values.map(\.text).joined(separator: ", ")
        case .attachment:
            return attachment?.fileName ?? ""
        case .undefined:
            return ""
        }
    }
    var actions: [Action] {
        var actions = [Action]()
        switch kind {
        case .text, .number, .note:
            actions.append(CopyAction(value: value))
        case .custom(let customFieldEntity):
            let x = customFieldEntity
                .schemes
                .enumerated()
                .map({ id, element in URLSchemeAction(entity: element, values: values.map(\.text)) })
            actions.append(contentsOf: x)
            actions.append(CopyAction(value: value))
        case .attachment:
            if let attachment = attachment {
                actions.append(AttachmentShowAction(attachment: attachment, showFile: showFile))
            }
        case .undefined:
            break
        }
        return actions
    }
    var isEmpty: Bool {
        switch kind {
        case .text, .number, .note:
            return text.isEmpty
        case .custom:
            return values.isEmpty
        case .attachment:
            return attachment == nil
        case .undefined:
            return true
        }
    }
    var color: Color {
        switch kind {
        case .text, .number, .note, .custom, .attachment:
            return .blue
        case .undefined:
            return .red
        }
    }
    var kinds: [FullKind] {
        run {
            let fetchRequest = CustomFieldEntity.sortedFetchRequest
            let entities = try context.fetch(fetchRequest)
            return [.text, .number, .note, .attachment] + entities.map(FullKind.custom)
        } ?? []
    }
    private var slotsNumberForValues: Int {
        switch kind {
        case .text, .number, .note, .undefined, .attachment:
            return 0
        case .custom(let customFieldEntity):
            return nodesNumber(among: customFieldEntity.orderedSchemes)
        }
    }
    private let _delete: (FieldViewModel) -> Void
    private let _addCustomField: () -> AnyPublisher<CustomFieldsListItem, Never>
    private let showFile: (URL) -> Void
    private var cancellable: AnyCancellable?

    init(
        field: Field,
        context: NSManagedObjectContext,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>,
        delete: @escaping (FieldViewModel) -> Void,
        showFile: @escaping (URL) -> Void
    ) throws {
        self.id = field.id
        self.title = field.title
        self.kind = FullKind(field.kind, context: context)
        switch field.kind {
        case .custom(_, let values):
            self.values = values.map(Value.init)
        case .number(let text), .text(let text), .note(let text):
            self.text = text
        case .attachment(let attachmentId):
            if let attachmentId = attachmentId {
                let fetchRequest = Attachment.sortedFetchRequest
                fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(Attachment.id), attachmentId as CVarArg)
                let entities = try context.fetch(fetchRequest)
                let attachment = entities.first
                self.attachment = attachment
            }
        }
        self.context = context
        self._addCustomField = addCustomField
        self._delete = delete
        self.showFile = showFile
    }

    init(context: NSManagedObjectContext,
         addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>,
         delete: @escaping (FieldViewModel) -> Void,
         showFile: @escaping (URL) -> Void
    ) {
        self.id = UUID()
        self.title = ""
        self.kind = .text
        self.values = []
        self.context = context
        self._addCustomField = addCustomField
        self._delete = delete
        self.showFile = showFile
    }

    func delete() {
        if let attachment = attachment {
            context.delete(attachment)
        }
        _delete(self)
    }

    func addCustomField() {
        cancellable = _addCustomField().sink { [weak self] item in
            self?.kind = .custom(item.entity)
        }
    }
    
    func addAttachment(url: URL) {
        run {
            let data = try Data(contentsOf: url)
            if let attachment = attachment {
                context.delete(attachment)
            }
            attachment = Attachment.insert(context: context, data: data, fileName: url.lastPathComponent)
        }
    }

    private func nodesNumber(among schemes: [SchemeEntity]) -> Int {
        run {
            var x = 0
            let regex = try NSRegularExpression(pattern: "<\\d>")
            for scheme in schemes {
                let url = scheme.url
                x = max(regex.matches(in: url, range: NSRange(location: 0, length: url.count)).count, x)
            }
            return x
        } ?? 1
    }

    private func updateNumberOfValuesIfNeeded() {
        guard values.count != slotsNumberForValues else { return }
        if values.count < slotsNumberForValues {
            values.append(contentsOf: (0 ..< slotsNumberForValues - values.count).map({ _ in Value(text: "") }))
        } else {
            let index = values.lastIndex(where: { !$0.text.isEmpty }) ?? 0
            values.removeLast(values.count - max(slotsNumberForValues, index + 1))
        }
    }
}
