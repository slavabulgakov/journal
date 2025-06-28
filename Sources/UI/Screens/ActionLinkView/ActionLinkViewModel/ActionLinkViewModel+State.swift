import UIKit

extension ActionLinkViewModel {
    struct State: Equatable {
        var title = ""
        var regexes = [String]()
        var keyboards = [String: UIKeyboardType]()

        var transformConfig = [String: ActionLink.VariableTransforms]()
        var schemes = [String: ActionLink.Scheme]() {
            didSet {
                transformConfig = update(transformConfig, by: schemes)
            }
        }

        init(_ link: ActionLink?) {
            guard let link else { return }
            title = link.title
            schemes = link.schemes
            regexes = link.regexes
            keyboards = link.keyboards
            transformConfig = update(link.transformConfig, by: schemes)
        }

        mutating func remove(_ scheme: ActionLink.Scheme) {
            schemes.removeValue(forKey: scheme.name)
        }

        private func update(_ transformConfig: [String: ActionLink.VariableTransforms], by schemes: [String: ActionLink.Scheme]) -> [String: ActionLink.VariableTransforms] {
            var result = [String: ActionLink.VariableTransforms]()
            for variable in schemes.variables {
                result[variable] = transformConfig[variable] ?? ActionLink.VariableTransforms(variable: variable, transforms: [])
            }
            return result
        }
    }
}
