import UIKit

extension ActionLinkViewModel {
    struct State: Equatable {
        var variablesTransformations: [ActionLink.VariableTransformations] {
            get { variablesTransformationsRaw.values.sorted { $0.variable < $1.variable } }
            set { variablesTransformationsRaw = Self.makeVariablesTransformationsRaw(newValue) }
        }
        var title = ""
        var regexes = [String]()
        var keyboards = [String: UIKeyboardType]()

        private var variablesTransformationsRaw = [String: ActionLink.VariableTransformations]()
        var schemes = [String: ActionLink.Scheme]() {
            didSet {
                variablesTransformationsRaw = update(variablesTransformationsRaw, by: schemes)
            }
        }

        init(_ link: ActionLink?) {
            guard let link else { return }
            title = link.title
            schemes = link.schemes
            regexes = link.regexes
            keyboards = link.keyboards
            variablesTransformationsRaw = Self.makeVariablesTransformationsRaw(link.variablesTransformations)
            variablesTransformationsRaw = update(variablesTransformationsRaw, by: schemes)
        }

        mutating func remove(_ scheme: ActionLink.Scheme) {
            schemes.removeValue(forKey: scheme.name)
        }

        private static func makeVariablesTransformationsRaw(_ variablesTransformations: [ActionLink.VariableTransformations]) -> [String: ActionLink.VariableTransformations] {
            Dictionary(variablesTransformations.map({ ($0.variable, $0) }), uniquingKeysWith: { first, _ in first })
        }

        private func update(_ transformations: [String: ActionLink.VariableTransformations], by schemes: [String: ActionLink.Scheme]) -> [String: ActionLink.VariableTransformations] {
            var result = [String: ActionLink.VariableTransformations]()
            for variable in schemes.variables {
                result[variable] = transformations[variable] ?? ActionLink.VariableTransformations(variable: variable, transformations: [])
            }
            return result
        }
    }
}
