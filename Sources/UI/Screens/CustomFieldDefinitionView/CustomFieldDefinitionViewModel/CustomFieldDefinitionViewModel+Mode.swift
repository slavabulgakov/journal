extension CustomFieldDefinitionViewModel {
    enum Mode {
        case add
        case edit(EntityID<CustomFieldDefinition>)
        case `import`(State)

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
