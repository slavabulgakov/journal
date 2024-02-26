import CoreData
import SwiftUI

extension EditFieldViewModel {
    enum Kind: CustomStringConvertible, Hashable {
        final class Value: Identifiable, InputWrapperViewModel {
            @Published var value: String
            let keyboard: UIKeyboardType
            let id = UUID()
            private var index: Int
            init(index: Int = 0, value: String, keyboard: UIKeyboardType = .default) {
                self.value = value
                self.index = index
                self.keyboard = keyboard
            }
        }

        final class AttachmentValue: InputWrapperViewModel {
            @Published var value: Attachment?

            init(attachment: Attachment?) {
                self.value = attachment
            }
        }

        final class ActionLinkValue {
            let link: ActionLink
            var values: [Kind.Value] {
                let maxNodesCount = link.orderedSchemes.maxNodesCount
                guard _values.count != maxNodesCount else { return _values }
                if _values.count < maxNodesCount {
                    _values.append(contentsOf: (0 ..< maxNodesCount - _values.count).map({ _ in Kind.Value(value: "") }))
                } else {
                    _values = Array(_values[0 ..< maxNodesCount])
                }
                return _values
            }
            private var _values: [Value]

            init(link: ActionLink, values: [Kind.Value]) {
                self.link = link
                _values = values
            }
        }

        case text(Value)
        case number(Value)
        case note(Value)
        case actionLink(ActionLinkValue)
        case attachment(AttachmentValue)
        case unsupported

        init(_ kind: Field.Kind, context: NSManagedObjectContext) throws {
            switch kind {
            case .text(let text): self = .text(Value(value: text))
            case .number(let text): self = .number(Value(value: text))
            case .note(let text): self = .note(Value(value: text))
            case .attachment(let attachment):
                let value = AttachmentValue(attachment: nil)
                if let attachmentId = attachment?.id {
                    let fetchRequest = Attachment.makeSortedUndeletedFetchRequest()
                    fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(Attachment.id), attachmentId as CVarArg)
                    let entities = try context.fetch(fetchRequest)
                    value.value = try entities.first.unwrap()
                }
                self = .attachment(value)
            case .actionLink(let linkId, let values):
                let link = try Self.fetchLink(context, idFieldName: #keyPath(ActionLink.id), id: linkId)
                let values = values.enumerated().map({ index, value in
                    let keyboard = link.keyboards[safe: index] ?? .default
                    let k: UIKeyboardType
                    switch keyboard {
                    case .default:
                        k = .default
                    case .url:
                        k = .URL
                    case .email:
                        k = .emailAddress
                    }
                    return Value(index: index, value: value, keyboard: k)
                })
                self = .actionLink(.init(link: link, values: values))
            case .unsupported:
                self = .unsupported
            }
        }

        private static func fetchLink(_ context: NSManagedObjectContext, idFieldName: String, id: UUID) throws -> ActionLink {
            let fetchRequest = ActionLink.makeSortedUndeletedFetchRequest()
            fetchRequest.predicate = NSPredicate(format: "%K == %@", idFieldName, id as CVarArg)
            return try context.fetch(fetchRequest).first.unwrap()
        }

        var description: String {
            switch self {
            case .text: return "Text"
            case .number: return "Number"
            case .note: return "Note"
            case .actionLink(let link): return link.link.name
            case .attachment: return "Attachment"
            case .unsupported: return "Unsupported type"
            }
        }

        static func == (lhs: Kind, rhs: Kind) -> Bool {
            switch (lhs, rhs) {
            case (.text, .text), (.number, .number), (.note, .note), (.attachment, .attachment), (.unsupported, .unsupported): true
            case (.actionLink(let leftLink), .actionLink(let rightLink)):
                leftLink.link.id == rightLink.link.id
            default: false
            }
        }

        func hash(into hasher: inout Hasher) {
            switch self {
            case .text: return hasher.combine("text")
            case .number: return hasher.combine("number")
            case .note: return hasher.combine("note")
            case .actionLink(let link): return hasher.combine(link.link.id)
            case .attachment: return hasher.combine("attachment")
            case .unsupported: return hasher.combine("unsupported")
            }
        }
    }
}
