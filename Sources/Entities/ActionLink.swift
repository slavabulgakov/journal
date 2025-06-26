import CoreData
import UIKit

final class ActionLink: NSManagedObject, Managed, Duplicatable {
    @NSManaged var title: String
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var schemesRaw: [String: String]
    @NSManaged fileprivate(set) var regexes: [String]
    @NSManaged fileprivate(set) var transformationsRaw: [String: [String: String]]
    @NSManaged fileprivate(set) var keyboardsRaw: [String: Int8]
    lazy var keyboards: [String: UIKeyboardType] = makeKeyboards() {
        didSet { keyboardsRaw = makeKeyboardsRaw() }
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
    
    var schemes: [Scheme] {
        get { schemesRaw.map(Scheme.init) }
        set { schemesRaw = makeShemesRaw(from: newValue) }
    }

    private func makeShemesRaw(from schemes: [Scheme]) -> [String: String] {
        var result = [String: String]()
        for scheme in schemes {
            result[scheme.name] = scheme.urlPattern
        }
        return result
    }

    lazy var variablesTransformations: [VariableTransformations] = makeVariableTransformations() {
        didSet { transformationsRaw = makeTransformationsRaw() }
    }

    private func makeVariableTransformations() -> [VariableTransformations] {
        var result = [VariableTransformations]()
        for (variable, transformations) in transformationsRaw {
            result.append(VariableTransformations(variable: variable, transformations: transformations.map(Transformation.init)))
        }
        return result
    }

    private func makeTransformationsRaw() -> [String: [String: String]] {
        var result = [String: [String: String]]()
        for transformations in variablesTransformations {
            guard !transformations.transformations.isEmpty else { continue }
            let tuples = transformations.transformations.map({ ($0.regex, $0.pattern) })
            result[transformations.variable] = Dictionary(tuples, uniquingKeysWith: { first, _ in first })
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
        object.transformationsRaw = transferActionLink.transformations
        object.keyboardsRaw = transferActionLink.keyboards
        return object
    }

    func removeAllSchemes() {
        schemes.removeAll()
    }

    func insert(_ scheme: Scheme) {
        schemes.append(scheme)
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

    struct VariableTransformations: Equatable {
        let variable: String
        var transformations: [Transformation] {
            get { _transformations.values.sorted(by: { $0.regex < $1.regex }) }
            set {
                _transformations = Self.makeTransformations(newValue)
            }
        }
        private var _transformations: [String: Transformation]

        init(variable: String, transformations: [Transformation]) {
            self.variable = variable
            _transformations = Self.makeTransformations(transformations)
        }

        private static func makeTransformations(_ transformations: [Transformation]) -> [String: Transformation] {
            Dictionary(transformations.map({ ($0.regex, $0) }), uniquingKeysWith: { first, _ in first })
        }
    }

    struct Transformation: Equatable {
        let regex: String
        let pattern: String
    }
    
    struct Scheme: Equatable {
        let name: String
        let urlPattern: String
    }
}
