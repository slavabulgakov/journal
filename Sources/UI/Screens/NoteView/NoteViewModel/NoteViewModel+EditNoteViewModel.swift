import SwiftUI
import CoreData

extension NoteViewModel {
    final class EditNoteViewModel: BaseViewModel {
        struct MenuCommand: Hashable {
            let id: String
            let name: String
            let action: () -> Void

            static func == (lhs: MenuCommand, rhs: MenuCommand) -> Bool {
                lhs.id == rhs.id
            }

            func hash(into hasher: inout Hasher) {
                hasher.combine(id)
            }
        }
        @Published var title: String
        @Published var fields = [EditFieldViewModel]()
        @Published var areMenuCommandsLoaded = false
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

        var words: Set<String> {
            get throws {
                let fields = try fields.map(makeField)
                return Set(title.words + fields.flatMap({ $0.title.words + $0.kind.words }))
            }
        }

        lazy var menuCommands: [MenuCommand] = {
            [
                makeAddFieldCommand(id: "text", name: "Text", makeKind: { _ in .text(.init(value: "")) }),
                makeAddFieldCommand(id: "number", name: "Number", makeKind: { _ in .number(.init(value: "")) }),
                makeAddFieldCommand(id: "note", name: "Note", makeKind: { _ in .note(.init(value: "")) }),
                makeAddFieldCommand(id: "attachment", name: "Attachment", makeKind: { .attachment(.init(context: $0, attachment: nil)) })
            ]
        }()

        private let context: NSManagedObjectContext
        private let coordinator: NoteViewCoordinator
        private let externalContent: ExternalContent

        init(title: String, data: Data?, context: NSManagedObjectContext, coordinator: NoteViewCoordinator, externalContent: ExternalContent) {
            self.title = title
            self.input = data
            self.context = context
            self.coordinator = coordinator
            self.externalContent = externalContent
        }

        func loadFields() {
            run {
                guard let input else {
                    fields = []
                    return
                }
                fields = try JSONDecoder().decode([Field].self, from: input).map({
                    try EditFieldViewModel(externalContent: externalContent, field: $0, context: context, delegate: self)
                })
            }
        }

        func addNewActionLinkField() {
            coordinator.addActionLink { link in
                let command = self.makeAddFieldCommand(id: "\(link.id)", name: link.title, makeKind: { _ in .actionLink(.init(link: link, values: [])) })
                self.menuCommands.append(command)
                command.action()
            }
        }

        func loadActionLinkMenuCommands() {
            guard !areMenuCommandsLoaded else { return }
            run {
                let fetchRequest = ActionLink.makeDefaultFetchRequest()
                menuCommands += try context.fetch(fetchRequest).map({ link in
                    makeAddFieldCommand(id: "actionLink\(link.id)", name: link.title, makeKind: { _ in .actionLink(.init(link: link, values: [])) })
                })
                areMenuCommandsLoaded = true
            }
        }

        private func makeAddFieldCommand(id: String, name: String, makeKind: @escaping (NSManagedObjectContext) -> EditFieldViewModel.Kind) -> MenuCommand {
            MenuCommand(id: id, name: name, action: { [weak self] in
                guard let self else { return }
                let field = EditFieldViewModel(externalContent: externalContent, kind: makeKind(context), title: name, context: context, delegate: self)
                fields.append(field)
            })
        }

        private func makeField(_ field: EditFieldViewModel) throws -> Field {
            let kind: Field.Kind
            switch field.kind {
            case .text(let value): kind = .text(value.value)
            case .number(let value): kind = .number(value.value)
            case .note(let value): kind = .note(value.value)
            case .actionLink(let link): 
                let variableValues = Dictionary(link.values.map({ ($0.variable, $0.value) }), uniquingKeysWith: { first, _ in first })
                kind = .actionLink(linkId: link.link.id, variableValues: variableValues)
            case .attachment(let value): kind = .attachment(value.value.map({ Field.Kind.Attachment(id: $0.id, fileName: $0.fileName) }))
            case .unsupported: throw JournalError.unexpected(localizedDescription: "Cannot save the field with unsupported type.")
            }

            return Field(id: field.id, title: field.title, kind: kind)
        }

        private func encode(_ fields: [Field]) -> String {
            fields.map({
                "\($0.title): \($0.kind.content.joined(separator: ", "))"
            })
            .joined(separator: "\n")
        }
    }
}

extension NoteViewModel.EditNoteViewModel: EditFieldViewModelDelegate {
    func delete(_ viewModel: EditFieldViewModel) {
        fields.removeAll(where: { $0.id == viewModel.id })
    }

    func showDataExtractor(actionLink: ActionLink, text: String, onExtracted: @escaping ([String: String]) -> Void) {
        coordinator.showDataExtractor(actionLink: actionLink, text: text, onFill: onExtracted)
    }
}

extension Field.Kind {
    var content: [String] {
        switch self {
        case .text(let string), .number(let string), .note(let string):
            [string]
        case .actionLink(_, let variableValues):
            variableValues.map { variable, value in "\(variable): \(value)" }
        case .attachment(let attachment):
            [attachment?.fileName ?? ""]
        case .unsupported:
            [""]
        }
    }

    var words: [String] {
        switch self {
        case .text(let string), .number(let string), .note(let string):
            string.words
        case .actionLink(_, let variableValues):
            variableValues.flatMap { variable, value in variable.words + value.words }
        case .attachment(let attachment):
            attachment?.fileName.words ?? []
        case .unsupported:
            [""]
        }
    }
}

extension String {
    var words: [String] {
        components(separatedBy: [",", ".", " ", "-"])
            .filter({ !$0.isEmpty })
            .map(\.localizedLowercase)
            .map({ $0.trimmingCharacters(in: .whitespacesAndNewlines) })
    }
}
