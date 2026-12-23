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
        @Published var fields = [EditFieldItem]()
        @Published var areMenuCommandsLoaded = false
        @Published var focusedField: UUID?
        var input: Data? {
            didSet {
                loadFields()
            }
        }
        var output: [Field] {
            get throws(JournalError) {
                do {
                    return try fields.compactMap(makeField)
                } catch let error as JournalError {
                    throw error
                } catch {
                    throw .unexpected(originalError: error)
                }
            }
        }

        lazy var menuCommands: [MenuCommand] = {
            [
                makeAddFieldCommand(
                    id: "text",
                    name: String(localized: "Text"),
                    makeKind: { _ in .text(.init(value: "")) }
                ),
                makeAddFieldCommand(
                    id: "phoneNumber",
                    name: String(localized: "Phone number"),
                    makeKind: { _ in .makePhoneNumberWithPhonePadKeyboard("") }
                ),
                makeAddLocationFieldCommand(
                    id: "location",
                    name: String(localized: "Location")
                ),
                makeAddFieldCommand(
                    id: "attachment",
                    name: String(localized: "Attachment"),
                    makeKind: { .attachment(.init(context: $0, attachment: nil)) }
                )
            ]
        }()

        private let viewContext: NSManagedObjectContext
        private let coordinator: NoteViewCoordinatorProtocol
        private let mapSnapshotService: MapSnapshotService

        init(data: Data?, viewContext: NSManagedObjectContext, coordinator: NoteViewCoordinatorProtocol, mapSnapshotService: MapSnapshotService) {
            self.input = data
            self.viewContext = viewContext
            self.coordinator = coordinator
            self.mapSnapshotService = mapSnapshotService
        }

        func loadFields() {
            run { () throws(JournalError) in
                guard let input else {
                    fields = makeNewNoteFields()
                    return
                }
                let fields = try JSONDecoder().journal.decode([Field].self, from: input)
                self.fields = try makeFields(fields)
            }
        }

        private func makeNewNoteFields() -> [EditFieldItem] {
            [
                .regular(
                    EditFieldViewModel(
                        kind: .text(.init(value: "")),
                        title: "Text",
                        viewContext: viewContext,
                        delegate: self
                    )
                )
            ]
        }

        private func fetchKeys(for fields: [Field]) -> (customFieldDefinitionIdentifiers: Set<String>, attachments: Set<UUID>) {
            var customFieldDefinitionIdentifiers = Set<String>()
            var attachmentIds = Set<UUID>()
            for field in fields {
                switch field.kind {
                case .phoneNumber:
                    customFieldDefinitionIdentifiers.insert(CustomFieldDefinition.phoneNumberIdentifier)
                case .customFieldDefinition(let identifier, _, _):
                    customFieldDefinitionIdentifiers.insert(identifier)
                case .attachment(let attachment?):
                    attachmentIds.insert(attachment.id)
                case .text, .unsupported, .attachment, .location:
                    break
                }
            }
            return (customFieldDefinitionIdentifiers, attachmentIds)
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
            case .location:
                log(.unexpected(reason: "Location field should be handled by the `EditLocationFieldViewModel"))
                editFieldKind = .unsupported
            case .phoneNumber(let phoneNumber):
                editFieldKind = .makePhoneNumberWithPhonePadKeyboard(phoneNumber)
            case .customFieldDefinition(let identifier, _, let variableValues):
                guard let customFieldDefinition = customFieldDefinitions[identifier] else {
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
                menuCommands += try fetchCustomFieldDefinitionsExcludingReservedFields().map({ customFieldDefinition in
                    makeAddFieldCommand(
                        id: "customFieldDefinition\(customFieldDefinition.id)",
                        name: customFieldDefinition.name,
                        makeKind: { _ in .customFieldDefinition(.init(customFieldDefinition: customFieldDefinition, values: [])) }
                    )
                })
                areMenuCommandsLoaded = true
            }
        }

        private func fetchCustomFieldDefinitionsExcludingReservedFields() throws(JournalError) -> [CustomFieldDefinition] {
            try viewContext
                .journal
                .fetch(CustomFieldDefinition.makeDefaultFetchRequest())
                .compactMap {
                    $0.isPhoneNumber || $0.isLocation ? nil : $0
                }
        }

        private func makeAddFieldCommand(id: String, name: String, makeKind: @escaping (NSManagedObjectContext) -> EditFieldViewModel.Kind) -> MenuCommand {
            MenuCommand(id: id, name: name, action: { [weak self] in
                guard let self else { return }
                let field = EditFieldViewModel(kind: makeKind(viewContext), title: name, viewContext: viewContext, delegate: self)
                fields.append(.regular(field))
                switch field.kind {
                case .text, .phoneNumber, .customFieldDefinition:
                    focusedField = field.id
                case .attachment, .unsupported:
                    break
                }
            })
        }

        private func makeAddLocationFieldCommand(id: String, name: String) -> MenuCommand {
            MenuCommand(id: id, name: name, action: { [weak self] in
                guard let self else { return }
                let field = EditLocationFieldViewModel(
                    title: name,
                    lat: 0,
                    lon: 0,
                    viewContext: viewContext,
                    mapSnapshotService: mapSnapshotService,
                    delegate: self
                )
                fields.append(.location(field))
            })
        }

        private func makeField(_ field: EditFieldItem) throws(JournalError) -> Field? {
            let kind: Field.Kind
            let title: String
            switch field {
            case .regular(let vm):
                guard !vm.isEmpty else { return nil }
                title = vm.title
                switch vm.kind {
                case .text(let value): kind = .text(value.value)
                case .phoneNumber(let value):
                    guard let normalized = value.value.normalizedPhoneNumber else {
                        throw .expected("Phone number must contain at least one digit.")
                    }
                    kind = .phoneNumber(normalized)
                case .customFieldDefinition(let customFieldDefinitionValue):
                    let variableValues = Dictionary(customFieldDefinitionValue.values.map({ ($0.variable, $0.value) }), uniquingKeysWith: { first, _ in first })
                    let customFieldDefinition = customFieldDefinitionValue.customFieldDefinition
                    kind = .customFieldDefinition(
                        identifier: customFieldDefinition.identifier,
                        name: customFieldDefinition.name,
                        variableValues: variableValues
                    )
                case .attachment(let value): kind = .attachment(value.value.map({ Field.Kind.Attachment(id: $0.id, fileName: $0.fileName) }))
                case .unsupported: throw .expected("Cannot save the field with unsupported type.")
                }
            case .location(let vm):
                title = vm.title
                kind = .location(lat: "\(vm.lat)", lon: "\(vm.lon)")
            }

            return Field(id: field.id, title: title, kind: kind)
        }

        func importFields() {
            let text = UIPasteboard.general.string ?? ""
            let externalContent = PrefilledExternalContent([.text: .text(text)])
            coordinator.showImportFieldsScreen(from: externalContent) { [weak self] fields in
                self?.importFields(fields)
            }
        }

        private func importFields(_ fields: [Field]) {
            run { () throws(JournalError) in
                let editFieldViewModels = try makeFields(fields)
                self.fields.append(contentsOf: editFieldViewModels)
            }
        }

        private func makeFields(_ fields: [Field]) throws(JournalError) -> [EditFieldItem] {
            let keys = fetchKeys(for: fields)
            let attachments: [UUID: Attachment] = try fetchEntities(keys: keys.attachments, keyPath: \Attachment.id)
            let customFieldDefinitions: [String: CustomFieldDefinition] = try fetchEntities(keys: keys.customFieldDefinitionIdentifiers, keyPath: \CustomFieldDefinition.identifier)
            return try fields.map { field throws(JournalError) in
                switch field.kind {
                case .location(let lat, let lon):
                    let doubleLat = try Double(lat).unwrap()
                    let doubleLon = try Double(lon).unwrap()
                    return .location(
                        EditLocationFieldViewModel(
                            id: field.id,
                            title: field.title,
                            lat: doubleLat,
                            lon: doubleLon,
                            viewContext: viewContext,
                            mapSnapshotService: mapSnapshotService,
                            delegate: self
                        )
                    )
                case .text, .phoneNumber, .customFieldDefinition, .attachment, .unsupported:
                    let kind = try makeKind(
                        field.kind,
                        customFieldDefinitions: customFieldDefinitions,
                        attachments: attachments
                    )
                    return .regular(
                        EditFieldViewModel(
                            field: field,
                            kind: kind,
                            viewContext: viewContext,
                            delegate: self
                        )
                    )
                }
            }
        }
    }
}

extension NoteViewModel.EditNoteViewModel: EditFieldViewModelDelegate {
    func deleteField(withID id: UUID) {
        fields.removeAll(where: { $0.id == id })
    }
}

private extension EditFieldViewModel.Kind {
    static func makePhoneNumberWithPhonePadKeyboard(_ phoneNumber: String) -> EditFieldViewModel.Kind {
        .phoneNumber(.init(value: phoneNumber, keyboard: .phonePad))
    }
}
