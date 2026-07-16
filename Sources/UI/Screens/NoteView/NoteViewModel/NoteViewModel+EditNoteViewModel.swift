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
        @Published var focusedField: UUID?
        var input: Data? {
            didSet {
                loadFields()
            }
        }
        var output: [Field] {
            get throws(JournalError) {
                try fields.filter({ !$0.isEmpty }).map(makeField)
            }
        }

        lazy var menuCommands: [MenuCommand] = {
            [
                makeAddFieldCommand(id: "text", name: "Text", makeKind: { _ in .text(.init(value: "")) }),
                makeAddFieldCommand(
                    id: "phoneNumber",
                    name: "Phone number",
                    makeKind: { _ in .makePhoneNumberWithPhonePadKeyboard("") }
                ),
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
                    fields = try makeNewNoteFields()
                    return
                }
                let fields = try JSONDecoder().journal.decode([Field].self, from: input)
                let keys = fetchKeys(for: fields)
                let attachments: [UUID: Attachment] = try fetchEntities(keys: keys.attachments, keyPath: \Attachment.id)
                let customFieldDefinitions: [String: CustomFieldDefinition] = try fetchEntities(keys: keys.customFieldDefinitionNames, keyPath: \CustomFieldDefinition.normalizedName)
                self.fields = try fields.map { field throws(JournalError) in
                    let kind = try makeKind(field.kind, customFieldDefinitions: customFieldDefinitions, attachments: attachments)
                    return EditFieldViewModel(field: field, kind: kind, viewContext: viewContext, delegate: self)
                }
            }
        }

        private func makeNewNoteFields() throws(JournalError) -> [EditFieldViewModel] {
            let customFieldDefinitionFields = try fetchCustomFieldDefinitionsExcludingPhoneNumber()
                .map { customFieldDefinition in
                    EditFieldViewModel(
                        kind: .customFieldDefinition(.init(customFieldDefinition: customFieldDefinition, values: [])),
                        title: customFieldDefinition.name,
                        viewContext: viewContext,
                        delegate: self
                    )
                }
            let staticFields = [
                EditFieldViewModel(
                    kind: .text(.init(value: "")),
                    title: "Text",
                    viewContext: viewContext,
                    delegate: self
                ),
                EditFieldViewModel(
                    kind: .makePhoneNumberWithPhonePadKeyboard(""),
                    title: "Phone number",
                    viewContext: viewContext,
                    delegate: self
                ),
                EditFieldViewModel(
                    kind: .attachment(.init(context: viewContext, attachment: nil)),
                    title: "Attachment",
                    viewContext: viewContext,
                    delegate: self),
            ]
            return staticFields + customFieldDefinitionFields
        }

        private func fetchKeys(for fields: [Field]) -> (customFieldDefinitionNames: Set<String>, attachments: Set<UUID>) {
            var customFieldDefinitionNames = Set<String>()
            var attachmentIds = Set<UUID>()
            for field in fields {
                switch field.kind {
                case .phoneNumber:
                    customFieldDefinitionNames.insert(CustomFieldDefinition.phoneNumberName.normalized)
                case .customFieldDefinition(let name, _):
                    customFieldDefinitionNames.insert(name.normalized)
                case .attachment(let attachment?):
                    attachmentIds.insert(attachment.id)
                case .text, .unsupported, .attachment:
                    break
                }
            }
            return (customFieldDefinitionNames, attachmentIds)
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

        private func makeKind(_ kind: Field.Kind, customFieldDefinitions: [String: CustomFieldDefinition], attachments: [UUID: Attachment]) throws(JournalError) -> EditFieldViewModel.Kind {
            let editFieldKind: EditFieldViewModel.Kind
            switch kind {
            case .phoneNumber(let phoneNumber):
                editFieldKind = .makePhoneNumberWithPhonePadKeyboard(phoneNumber)
            case .customFieldDefinition(let name, let variableValues):
                guard let customFieldDefinition = customFieldDefinitions[name.normalized] else {
                    editFieldKind = .unsupported
                    break
                }
                let values = variableValues.map({ variable, value in
                    let keyboard = customFieldDefinition.keyboards[variable] ?? .default
                    return EditFieldViewModel.Kind.InputValueViewModel(variable: variable, value: value, keyboard: keyboard)
                })
                editFieldKind = .customFieldDefinition(.init(customFieldDefinition: customFieldDefinition, values: values))

            case .attachment(let attachment):
                let value = EditFieldViewModel.Kind.AttachmentViewModel(context: viewContext, attachment: nil)
                if let attachmentId = attachment?.id {
                    value.value = attachments[attachmentId]
                }
                editFieldKind = .attachment(value)
            case .text(let text): editFieldKind = .text(.init(value: text))
            case .unsupported: editFieldKind = .unsupported
            }
            return editFieldKind
        }

        func addNewCustomFieldDefinition() {
            coordinator.addCustomFieldDefinition { customFieldDefinition in
                let command = self.makeAddFieldCommand(id: "\(customFieldDefinition.id)", name: customFieldDefinition.name, makeKind: { _ in .customFieldDefinition(.init(customFieldDefinition: customFieldDefinition, values: [])) })
                self.menuCommands.append(command)
                command.action()
            }
        }

        func loadCustomFieldMenuCommands() {
            guard !areMenuCommandsLoaded else { return }
            run { () throws(JournalError) in
                menuCommands += try fetchCustomFieldDefinitionsExcludingPhoneNumber().map({ customFieldDefinition in
                    makeAddFieldCommand(
                        id: "customFieldDefinition\(customFieldDefinition.id)",
                        name: customFieldDefinition.name,
                        makeKind: { _ in .customFieldDefinition(.init(customFieldDefinition: customFieldDefinition, values: [])) }
                    )
                })
                areMenuCommandsLoaded = true
            }
        }

        private func fetchCustomFieldDefinitionsExcludingPhoneNumber() throws(JournalError) -> [CustomFieldDefinition] {
            try viewContext
                .journal
                .fetch(CustomFieldDefinition.makeDefaultFetchRequest())
                .compactMap {
                    $0.isPhoneNumber ? nil : $0
                }
        }

        private func makeAddFieldCommand(id: String, name: String, makeKind: @escaping (NSManagedObjectContext) -> EditFieldViewModel.Kind) -> MenuCommand {
            MenuCommand(id: id, name: name, action: { [weak self] in
                guard let self else { return }
                let field = EditFieldViewModel(kind: makeKind(viewContext), title: name, viewContext: viewContext, delegate: self)
                fields.append(field)
                switch field.kind {
                case .text, .phoneNumber, .customFieldDefinition:
                    focusedField = field.id
                case .attachment, .unsupported:
                    break
                }
            })
        }

        private func makeField(_ field: EditFieldViewModel) throws(JournalError) -> Field {
            let kind: Field.Kind
            switch field.kind {
            case .text(let value): kind = .text(value.value)
            case .phoneNumber(let value):
                guard let normalized = value.value.normalizedPhoneNumber else {
                    throw JournalError.expected(localizedDescription: "Phone number must contain at least one digit.")
                }
                kind = .phoneNumber(normalized)
            case .customFieldDefinition(let customFieldDefinition):
                let variableValues = Dictionary(customFieldDefinition.values.map({ ($0.variable, $0.value) }), uniquingKeysWith: { first, _ in first })
                kind = .customFieldDefinition(name: customFieldDefinition.customFieldDefinition.name, variableValues: variableValues)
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

private extension EditFieldViewModel.Kind {
    static func makePhoneNumberWithPhonePadKeyboard(_ phoneNumber: String) -> EditFieldViewModel.Kind {
        .phoneNumber(.init(value: phoneNumber, keyboard: .phonePad))
    }
}
