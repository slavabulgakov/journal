import CoreData
import UIKit

final class ActionLink: NSManagedObject, Managed, Duplicatable {
    @NSManaged var title: String
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var schemesRaw: [String: String]
    @NSManaged fileprivate(set) var regexes: [String]
    @NSManaged fileprivate(set) var transformConfigRaw: [String: [[String: String]]]
    @NSManaged fileprivate(set) var keyboardsRaw: [String: Int8]

    var keyboards: [String: UIKeyboardType] {
        get { makeKeyboards() }
        set { keyboardsRaw = makeKeyboardsRaw() }
    }

    private func makeKeyboards() -> [String: UIKeyboardType] {
        keyboardsRaw.mapValues({
            if let keyboard = UIKeyboardType(rawValue: Int($0)) { return keyboard }
            log(log: "Unsupported keyboard type: \($0)", type: .error)
            return .default
        })
    }

    private func makeKeyboardsRaw() -> [String: Int8] {
        var result = [String: Int8]()
        for variable in schemes.variables {
            result[variable] = Int8((keyboards[variable] ?? .default).rawValue)
        }
        return result
    }
    
    var schemes: [String: Scheme] {
        get { Dictionary(schemesRaw.map({ ($0.key, Scheme(name: $0.key, urlPattern: $0.value)) }), uniquingKeysWith: { first, _ in first }) }
        set { schemesRaw = newValue.mapValues(\.urlPattern) }
    }

    var transformConfig: [String: VariableTransforms] {
        get { makeTransformConfig() }
        set { transformConfigRaw = makeTransformConfigRaw(newValue) }
    }

    private func makeTransformConfig() -> [String: VariableTransforms] {
        var result = [String: VariableTransforms]()
        for (variable, transformsRaw) in transformConfigRaw {
            let transforms = transformsRaw.compactMap(\.first).map(Transform.init)
            assert2(transforms.count == transformsRaw.count, "Some transforms are missing")
            result[variable] = VariableTransforms(variable: variable, transforms: transforms)
        }
        return result
    }

    private func makeTransformConfigRaw(_ transformConfig: [String: VariableTransforms]) -> [String: [[String: String]]] {
        var result = [String: [[String: String]]]()
        for (_, variableTransforms) in transformConfig {
            guard !variableTransforms.transforms.isEmpty else { continue }
            result[variableTransforms.variable] = variableTransforms.transforms.map({ [$0.regex: $0.pattern] })
        }
        return result
    }

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [
            NSSortDescriptor(key: #keyPath(created), ascending: false),
        ]
    }

    static func insert(into context: NSManagedObjectContext) -> ActionLink {
        let object = ActionLink(context: context)
        object.id = UUID()
        object.created = .now
        return object
    }

    static func insert(_ transferActionLink: TransferContainer.TransferActionLink, into context: NSManagedObjectContext) -> ActionLink {
        let object = ActionLink.insert(into: context)
        object.title = transferActionLink.title
        object.schemesRaw = transferActionLink.schemes
        object.regexes = transferActionLink.regexes
        object.transformConfigRaw = transferActionLink.transformConfig
        object.keyboardsRaw = transferActionLink.keyboards
        return object
    }

    func removeAllSchemes() {
        schemes.removeAll()
    }

    func insert(_ scheme: Scheme) {
        schemes[scheme.name] = scheme
    }
    
    func reconnectRelationships(to winner: ActionLink) {}
    
    func updateCreated(_ date: Date) {
        created = date
    }
    
    func markAsDeduplicated() {
        deduplicated = .now
    }

    func setRegexes(_ regexes: [String]) {
        self.regexes = regexes
    }

    struct VariableTransforms: Equatable {
        let variable: String
        var transforms: [Transform]
    }

    struct Transform: Hashable {
        let regex: String
        let pattern: String
    }
    
    struct Scheme: Equatable {
        let name: String
        let urlPattern: String
    }
}
