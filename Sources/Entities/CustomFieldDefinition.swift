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
    @NSManaged fileprivate(set) var keyboardsRaw: [String: Int8]
    @NSManaged fileprivate(set) var permanentlyDeleted: Date?
    @NSManaged fileprivate(set) var isSystemPrefilled: Bool

    @objc fileprivate(set) var name: String {
        set {
            willChangeValue(forKey: #keyPath(CustomFieldDefinition.name))
            primitiveName = newValue
            normalizedName = newValue.normalized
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
        let result = actionsRaw.compactMap(\.first).map(Action.init)
        assert2(actionsRaw.count == result.count, "Some actions are missing")
        return result
    }

    var isPhoneNumber: Bool {
        normalizedName == Self.phoneNumberName.normalized
    }

    func change(name: String, keyboards: [String: UIKeyboardType], actions: [Action], regexes: [String]) {
        self.name = name
        actionsRaw = actions.map({ [$0.name: $0.urlTemplate] })
        keyboardsRaw = makeKeyboardsRaw(newKeyboards: keyboards)
        self.regexes = regexes
        edited = .now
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

    func phoneNumberVariableValues(_ phoneNumber: String) -> [String: String] {
        Dictionary(actions.variables.map { ($0, phoneNumber) }, uniquingKeysWith: { first, _ in first })
    }

    func markAsPermanentlyDeleted() {
        permanentlyDeleted = .now
    }

    func markAsSystemPrefilled() {
        isSystemPrefilled = true
    }

    struct Action: Equatable {
        let name: String
        let urlTemplate: String
    }
}
