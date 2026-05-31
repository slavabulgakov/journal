import UIKit

extension CustomFieldDefinitionViewModel {
    struct State: Equatable {
        var name = ""
        var regexes = [String]()
        var keyboards = [String: UIKeyboardType]()
        var isNameEditable = true
        var isDeleteEnabled = true
        var actions = [CustomFieldDefinition.Action]()

        init(_ customFieldDefinition: CustomFieldDefinition?) {
            guard let customFieldDefinition else { return }
            name = customFieldDefinition.name
            actions = customFieldDefinition.actions
            regexes = customFieldDefinition.regexes
            keyboards = customFieldDefinition.keyboards
            isNameEditable = !customFieldDefinition.isPhoneNumber
            isDeleteEnabled = !customFieldDefinition.isPhoneNumber
        }

        mutating func remove(_ action: CustomFieldDefinition.Action) {
            actions.removeAll(where: { $0.name == action.name })
        }
    }
}
