import UIKit

extension CustomFieldDefinitionViewModel {
    struct State: Equatable {
        var name = ""
        var regexes = [String]()
        var keyboards = [String: UIKeyboardType]()
        var transformConfig = [String: CustomFieldDefinition.VariableTransforms]()
        var actions = [CustomFieldDefinition.Action]() {
            didSet {
                transformConfig = transformConfig.updated(by: actions)
            }
        }

        init(_ customFieldDefinition: CustomFieldDefinition?) {
            guard let customFieldDefinition else { return }
            name = customFieldDefinition.name
            actions = customFieldDefinition.actions
            regexes = customFieldDefinition.regexes
            keyboards = customFieldDefinition.keyboards
            transformConfig = customFieldDefinition.transformConfig.updated(by: actions)
        }

        mutating func remove(_ action: CustomFieldDefinition.Action) {
            actions.removeAll(where: { $0.name == action.name })
        }
    }
}

private extension Dictionary where Key == String, Value == CustomFieldDefinition.VariableTransforms {
    func updated(by actions: [CustomFieldDefinition.Action]) -> [String: CustomFieldDefinition.VariableTransforms] {
        var result = [String: CustomFieldDefinition.VariableTransforms]()
        for variable in actions.variables {
            result[variable] = self[variable] ?? CustomFieldDefinition.VariableTransforms(variable: variable, transforms: [])
        }
        return result
    }
}
