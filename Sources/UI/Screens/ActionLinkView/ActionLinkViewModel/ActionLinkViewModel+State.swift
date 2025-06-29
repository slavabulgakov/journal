import UIKit

extension ActionLinkViewModel {
    struct State: Equatable {
        var title = ""
        var regexes = [String]()
        var keyboards = [String: UIKeyboardType]()
        var transformConfig: [String: ActionLink.VariableTransforms]
        var schemes = [ActionLink.Scheme]() {
            didSet {
                transformConfig = transformConfig.updated(by: schemes)
            }
        }

        init(_ link: ActionLink?) {
            transformConfig = (link?.transformConfig ?? [:]).updated(by: schemes)
            guard let link else { return }
            title = link.title
            schemes = link.schemes
            regexes = link.regexes
            keyboards = link.keyboards
        }

        mutating func remove(_ scheme: ActionLink.Scheme) {
            schemes.removeAll(where: { $0.name == scheme.name })
        }
    }
}

private extension Dictionary where Key == String, Value == ActionLink.VariableTransforms {
    func updated(by schemes: [ActionLink.Scheme]) -> [String: ActionLink.VariableTransforms] {
        var result = [String: ActionLink.VariableTransforms]()
        for variable in schemes.variables {
            result[variable] = self[variable] ?? ActionLink.VariableTransforms(variable: variable, transforms: [])
        }
        return result
    }
}
