import SwiftUI
import CoreData

extension NoteViewModel {
    final class EditNoteViewModel: BaseViewModel {
        @Published var title: String
        @Published var fields = [EditFieldViewModel]()
        var input: Data? {
            didSet {
                loadFields()
            }
        }
        var output: Data {
            get throws {
                try JSONEncoder().encode(fields.map(makeField))
            }
        }

        var content: String {
            get throws {
                let fields = encode(try fields.map(makeField))
                return "\(title)\n\(fields)"
            }
        }

        private let context: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator

        init(title: String, data: Data?, context: NSManagedObjectContext, coordinator: NoteViewCoordinator) {
            self.title = title
            self.input = data
            self.context = context
            self.coordinator = coordinator
        }

        func loadFields() {
            run {
                guard let input else {
                    fields = []
                    return
                }
                fields = try JSONDecoder().decode([Field].self, from: input).map({
                    try EditFieldViewModel(
                        field: $0,
                        context: context,
                        addActionLink: coordinator.addActionLink,
                        showDataExtractor: coordinator.showDataExtractor,
                        delete: { [weak self] in
                            self?.delete(item: $0)
                        }
                    )
                })
            }
        }

        func add() {
            fields.append(
                EditFieldViewModel(
                    context: context,
                    addActionLink: coordinator.addActionLink,
                    showDataExtractor: coordinator.showDataExtractor,
                    delete: { [weak self] in
                        self?.delete(item: $0)
                    }
                )
            )
        }

        private func delete(item: EditFieldViewModel) {
            fields.removeAll(where: { $0.id == item.id })
        }

        private func makeField(_ field: EditFieldViewModel) throws -> Field {
            let kind: Field.Kind
            switch field.kind {
            case .text(let value): kind = .text(value.value)
            case .number(let value): kind = .number(value.value)
            case .note(let value): kind = .note(value.value)
            case .actionLink(let link): kind = .actionLink(linkId: link.link.id, values: link.values.map(\.value))
            case .attachment(let value): kind = .attachment(value.value.map({ Field.Kind.Attachment(id: $0.id, fileName: $0.fileName) }))
            case .unsupported: throw JournalError.unexpected(localizedDescription: "Cannot save the field with unsupported type.")
            }

            return Field(id: field.id, title: field.title, kind: kind)
        }

        private func encode(_ fields: [Field]) -> String {
            fields.map({
                "\($0.title): \($0.kind.values.joined(separator: ", "))"
            })
            .joined(separator: "\n")
        }
    }
}

private extension Field.Kind {
    var values: [String] {
        switch self {
        case .text(let string), .number(let string), .note(let string):
            [string]
        case .actionLink(_, let values):
            values
        case .attachment(let attachment):
            [attachment?.fileName ?? ""]
        case .unsupported:
            [""]
        }
    }
}
