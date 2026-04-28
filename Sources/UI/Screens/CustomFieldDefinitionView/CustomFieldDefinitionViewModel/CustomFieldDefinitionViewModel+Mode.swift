extension CustomFieldDefinitionViewModel {
    enum Mode {
        case add
        case edit(EntityID<CustomFieldDefinition>)
        case `import`(EntityID<CustomFieldDefinition>)

        var customFieldDefinition: EntityID<CustomFieldDefinition>? {
            switch self {
            case .add: nil
            case .edit(let link), .import(let link): link
            }
        }

        var isEditable: Bool {
            switch self {
            case .import: false
            case .add, .edit: true
            }
        }

        var isModal: Bool {
            switch self {
            case .add, .import: true
            case .edit: false
            }
        }

        var exportEnabled: Bool {
            switch self {
            case .add, .import: false
            case .edit: true
            }
        }
    }
}
