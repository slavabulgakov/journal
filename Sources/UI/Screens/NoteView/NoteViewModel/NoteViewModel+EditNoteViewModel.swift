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
        @Published var fields = [EditFieldViewModel]()
        @Published var areMenuCommandsLoaded = false
        var input: Data? {
            didSet {
                loadFields()
            }
        }
        var output: Data {
            get throws(JournalError) {
                let fields = try fields.map(makeField)
                return try JournalError.wrap(JSONEncoder().encode(fields))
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

        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinatorProtocol

        init(data: Data?, viewContext: NSManagedObjectContext, coordinator: NoteViewCoordinatorProtocol) {
            self.input = data
            self.viewContext = viewContext
            self.coordinator = coordinator
        }

        func loadFields() {
            run { () throws(JournalError) in
                guard let input else {
                    fields = []
                    return
                }
                let fields = try JournalError.wrap(JSONDecoder().decode([Field].self, from: input))
                let keys = fetchKeys(for: fields)
                let attachments: [UUID: Attachment] = try fetchEntities(keys: keys.attachments, keyPath: \Attachment.id)
                let actionLinks: [String: ActionLink] = try fetchEntities(keys: keys.actionLinks, keyPath: \ActionLink.normalizedName)
                self.fields = try fields.map { field throws(JournalError) in
                    let kind = try makeKind(field.kind, actionLinks: actionLinks, attachments: attachments)
                    return EditFieldViewModel(field: field, kind: kind, viewContext: viewContext, delegate: self)
                }
            }
        }

        private func fetchKeys(for fields: [Field]) -> (actionLinks: Set<String>, attachments: Set<UUID>) {
            var actionLinkIds = Set<String>()
            var attachmentIds = Set<UUID>()
            for field in fields {
                switch field.kind {
                case .actionLink(let name, _):
                    actionLinkIds.insert(name.normalized)
                case .attachment(let attachment?):
                    attachmentIds.insert(attachment.id)
                case .text, .number, .note, .unsupported, .attachment:
                    break
                }
            }
            return (actionLinkIds, attachmentIds)
        }

        private func fetchEntities<Entity: Managed&Duplicatable, Key: Hashable>(
            keys: Set<Key>,
            keyPath: KeyPath<Entity, Key>
        ) throws(JournalError) -> [Key: Entity] {
            guard !keys.isEmpty else { return [:] }
            let keyFieldName = NSExpression(forKeyPath: keyPath).keyPath
            let predicate = NSPredicate(format: "%K IN %@", keyFieldName, keys)
            let fetchRequest = Entity.makeDefaultFetchRequest([predicate])
            fetchRequest.returnsObjectsAsFaults = false
            let entities = try viewContext.journal.fetch(fetchRequest).map({ ($0[keyPath: keyPath], $0) })
            return Dictionary(entities, uniquingKeysWith: { first, _ in first })
        }

        private func makeKind(_ kind: Field.Kind, actionLinks: [String: ActionLink], attachments: [UUID: Attachment]) throws(JournalError) -> EditFieldViewModel.Kind {
            let editFieldKind: EditFieldViewModel.Kind
            switch kind {
            case .actionLink(let name, let variableValues):
                guard let link = actionLinks[name.normalized] else {
                    editFieldKind = .unsupported
                    break
                }
                let values = variableValues.map({ variable, value in
                    let keyboard = link.keyboards[variable] ?? .default
                    return EditFieldViewModel.Kind.InputValueViewModel(variable: variable, value: value, keyboard: keyboard)
                })
                editFieldKind = .actionLink(.init(link: link, values: values))

            case .attachment(let attachment):
                let value = EditFieldViewModel.Kind.AttachmentViewModel(context: viewContext, attachment: nil)
                if let attachmentId = attachment?.id {
                    value.value = attachments[attachmentId]
                }
                editFieldKind = .attachment(value)
            case .text(let text): editFieldKind = .text(.init(value: text))
            case .number(let text): editFieldKind = .number(EditFieldViewModel.Kind.InputValueViewModel(value: text))
            case .note(let text): editFieldKind = .note(EditFieldViewModel.Kind.InputValueViewModel(value: text))
            case .unsupported: editFieldKind = .unsupported
            }
            return editFieldKind
        }

        func addNewActionLinkField() {
            coordinator.addActionLink { link in
                let command = self.makeAddFieldCommand(id: "\(link.id)", name: link.name, makeKind: { _ in .actionLink(.init(link: link, values: [])) })
                self.menuCommands.append(command)
                command.action()
            }
        }

        func loadActionLinkMenuCommands() {
            guard !areMenuCommandsLoaded else { return }
            run { () throws(JournalError) in
                let fetchRequest = ActionLink.makeDefaultFetchRequest()
                menuCommands += try viewContext.journal.fetch(fetchRequest).map({ link in
                    makeAddFieldCommand(id: "actionLink\(link.id)", name: link.name, makeKind: { _ in .actionLink(.init(link: link, values: [])) })
                })
                areMenuCommandsLoaded = true
            }
        }

        private func makeAddFieldCommand(id: String, name: String, makeKind: @escaping (NSManagedObjectContext) -> EditFieldViewModel.Kind) -> MenuCommand {
            MenuCommand(id: id, name: name, action: { [weak self] in
                guard let self else { return }
                let field = EditFieldViewModel(kind: makeKind(viewContext), title: name, viewContext: viewContext, delegate: self)
                fields.append(field)
            })
        }

        private func makeField(_ field: EditFieldViewModel) throws(JournalError) -> Field {
            let kind: Field.Kind
            switch field.kind {
            case .text(let value): kind = .text(value.value)
            case .number(let value): kind = .number(value.value)
            case .note(let value): kind = .note(value.value)
            case .actionLink(let link): 
                let variableValues = Dictionary(link.values.map({ ($0.variable, $0.value) }), uniquingKeysWith: { first, _ in first })
                kind = .actionLink(name: link.link.name, variableValues: variableValues)
            case .attachment(let value): kind = .attachment(value.value.map({ Field.Kind.Attachment(id: $0.id, fileName: $0.fileName) }))
            case .unsupported: throw JournalError.expected(localizedDescription: "Cannot save the field with unsupported type.")
            }

            return Field(id: field.id, title: field.title, kind: kind)
        }
    }
}

extension NoteViewModel.EditNoteViewModel: EditFieldViewModelDelegate {
    func delete(_ viewModel: EditFieldViewModel) {
        fields.removeAll(where: { $0.id == viewModel.id })
    }
}
