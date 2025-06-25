import UIKit

extension ActionLinkViewModel {
    struct State: Equatable {
        var schemes: [ActionLink.Scheme] {
            get { schemesRaw.values.sorted { $0.name < $1.name } }
            set {
                schemesRaw = Self.makeSchemesRaw(newValue)
                variablesTransformationsRaw = update(variablesTransformationsRaw, by: schemesRaw)
            }
        }
        var variablesTransformations: [ActionLink.VariableTransformations] {
            get { variablesTransformationsRaw.values.sorted { $0.variable < $1.variable } }
            set { variablesTransformationsRaw = Self.makeVariablesTransformationsRaw(newValue) }
        }
        var title = ""
        var regexes = [String]()
        var keyboards = [String: UIKeyboardType]()

        private var variablesTransformationsRaw = [String: ActionLink.VariableTransformations]()
        private var schemesRaw = [String: ActionLink.Scheme]()

        init(_ link: ActionLink?) {
            guard let link else { return }
            title = link.title
            schemesRaw = Self.makeSchemesRaw(link.schemes)
            regexes = link.regexes
            keyboards = link.keyboards
            variablesTransformationsRaw = Self.makeVariablesTransformationsRaw(link.variablesTransformations)
            variablesTransformationsRaw = update(variablesTransformationsRaw, by: schemesRaw)
        }

        mutating func remove(_ scheme: ActionLink.Scheme) {
            schemesRaw.removeValue(forKey: scheme.name)
        }

        private static func makeVariablesTransformationsRaw(_ variablesTransformations: [ActionLink.VariableTransformations]) -> [String: ActionLink.VariableTransformations] {
            Dictionary(variablesTransformations.map({ ($0.variable, $0) }), uniquingKeysWith: { first, _ in first })
        }

        private func update(_ transformations: [String: ActionLink.VariableTransformations], by schemesRaw: [String: ActionLink.Scheme]) -> [String: ActionLink.VariableTransformations] {
            var result = [String: ActionLink.VariableTransformations]()
            for variable in schemesRaw.values.variables {
                result[variable] = transformations[variable] ?? ActionLink.VariableTransformations(variable: variable, transformations: [])
            }
            return result
        }

        private static func makeSchemesRaw(_ schemes: [ActionLink.Scheme]) -> [String: ActionLink.Scheme] {
            Dictionary(schemes.map({ ($0.name, $0) }), uniquingKeysWith: { first, _ in first })
        }
    }
}
