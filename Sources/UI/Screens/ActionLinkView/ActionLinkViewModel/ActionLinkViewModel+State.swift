import UIKit

extension CustomFieldDefinitionViewModel {
    struct State: Equatable {
        var name = ""
        var regexes = [String]()
        var keyboards = [String: UIKeyboardType]()
        var transformConfig = [String: CustomFieldDefinition.VariableTransforms]()
        var schemes = [CustomFieldDefinition.Scheme]() {
            didSet {
                transformConfig = transformConfig.updated(by: schemes)
            }
        }

        init(_ link: CustomFieldDefinition?) {
            guard let link else { return }
            name = link.name
            schemes = link.schemes
            regexes = link.regexes
            keyboards = link.keyboards
            transformConfig = link.transformConfig.updated(by: schemes)
        }

        mutating func remove(_ scheme: CustomFieldDefinition.Scheme) {
            schemes.removeAll(where: { $0.name == scheme.name })
        }
    }
}

private extension Dictionary where Key == String, Value == CustomFieldDefinition.VariableTransforms {
    func updated(by schemes: [CustomFieldDefinition.Scheme]) -> [String: CustomFieldDefinition.VariableTransforms] {
        var result = [String: CustomFieldDefinition.VariableTransforms]()
        for variable in schemes.variables {
            result[variable] = self[variable] ?? CustomFieldDefinition.VariableTransforms(variable: variable, transforms: [])
        }
        return result
    }
}
