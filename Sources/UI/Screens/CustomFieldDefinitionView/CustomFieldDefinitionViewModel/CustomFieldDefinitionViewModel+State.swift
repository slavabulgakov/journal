import UIKit

extension CustomFieldDefinitionViewModel {
    struct State: Equatable {
        var name = ""
        var identifier = ""
        var regexes = [String]()
        var keyboards = [String: UIKeyboardType]()
        var actions = [CustomFieldDefinition.Action]()
        var isKeyboardPickerDisabled = false

        init(_ customFieldDefinition: CustomFieldDefinition?) {
            guard let customFieldDefinition else { return }
            name = customFieldDefinition.name
            identifier = customFieldDefinition.identifier
            actions = customFieldDefinition.actions
            regexes = customFieldDefinition.regexes
            keyboards = customFieldDefinition.keyboards
            isKeyboardPickerDisabled = customFieldDefinition.isPhoneNumber
        }

        mutating func remove(_ action: CustomFieldDefinition.Action) {
            actions.removeAll(where: { $0.name == action.name })
        }
    }
}
