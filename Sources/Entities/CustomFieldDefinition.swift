import CoreData
import UIKit

final class CustomFieldDefinition: NSManagedObject, Managed, Duplicatable {
    static let phoneNumberName = "Phone number"

    @NSManaged fileprivate var primitiveName: String
    @NSManaged fileprivate(set) var normalizedName: String
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var edited: Date
    @NSManaged fileprivate(set) var actionsRaw: [[String: String]]
    @NSManaged fileprivate(set) var regexes: [String]
    @NSManaged fileprivate(set) var transformConfigRaw: [String: [[String: String]]]
    @NSManaged fileprivate(set) var keyboardsRaw: [String: Int8]

    @objc var name: String {
        set {
            willChangeValue(forKey: #keyPath(CustomFieldDefinition.name))
            primitiveName = newValue
            normalizedName = newValue.normalized
            edited = .now
            didChangeValue(forKey: #keyPath(CustomFieldDefinition.name))
        }
        get {
            willAccessValue(forKey: #keyPath(CustomFieldDefinition.name))
            let value = primitiveName
            didAccessValue(forKey: #keyPath(CustomFieldDefinition.name))
            return value
        }
    }

    var keyboards: [String: UIKeyboardType] {
        get { makeKeyboards() }
        set {
            keyboardsRaw = makeKeyboardsRaw(newKeyboards: newValue)
            edited = .now
        }
    }

    private func makeKeyboards() -> [String: UIKeyboardType] {
        keyboardsRaw.mapValues({
            if let keyboard = UIKeyboardType(rawValue: Int($0)) { return keyboard }
            log(log: "Unsupported keyboard type: \($0)", type: .error)
            return .default
        })
    }

    private func makeKeyboardsRaw(newKeyboards: [String: UIKeyboardType]) -> [String: Int8] {
        var result = [String: Int8]()
        for variable in actions.variables {
            result[variable] = Int8((newKeyboards[variable] ?? .default).rawValue)
        }
        return result
    }
    
    var actions: [Action] {
        get {
            let result = actionsRaw.compactMap(\.first).map(Action.init)
            assert2(actionsRaw.count == result.count, "Some actions are missing")
            return result
        }
        set {
            actionsRaw = newValue.map({ [$0.name: $0.urlTemplate] })
            edited = .now
        }
    }

    var isPhoneNumber: Bool {
        name == Self.phoneNumberName
    }

    var transformConfig: [String: VariableTransforms] {
        get { makeTransformConfig() }
        set {
            transformConfigRaw = makeTransformConfigRaw(newValue)
            edited = .now
        }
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
            NSSortDescriptor(key: #keyPath(edited), ascending: false),
        ]
    }

    static func insert(into context: NSManagedObjectContext, name: String) -> CustomFieldDefinition {
        let object = CustomFieldDefinition(context: context)
        object.id = UUID()
        let created = Date.now
        object.created = created
        object.edited = created
        object.name = name
        return object
    }

    static func insert(_ transferCustomFieldDefinition: TransferContainer.TransferCustomFieldDefinition, into context: NSManagedObjectContext) -> CustomFieldDefinition {
        let object = CustomFieldDefinition.insert(into: context, name: transferCustomFieldDefinition.name)
        object.actionsRaw = transferCustomFieldDefinition.actions
        object.regexes = transferCustomFieldDefinition.regexes
        object.transformConfigRaw = [:]
        object.keyboardsRaw = transferCustomFieldDefinition.keyboards
        return object
    }

    func reconnectRelationships(to winner: CustomFieldDefinition) {}
    
    func updateCreated(_ date: Date) {
        created = date
        edited = date
    }
    
    func markAsDeduplicated() {
        deduplicated = .now
    }

    func setRegexes(_ regexes: [String]) {
        self.regexes = regexes
    }

    func phoneNumberVariableValues(_ phoneNumber: String) -> [String: String] {
        Dictionary(uniqueKeysWithValues: actions.variables.map { ($0, phoneNumber) })
    }

    struct VariableTransforms: Equatable {
        let variable: String
        var transforms: [Transform]
    }

    struct Transform: Hashable {
        let regex: String
        let pattern: String
    }
    
    struct Action: Equatable {
        let name: String
        let urlTemplate: String
    }
}
