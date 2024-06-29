import CoreData
import UIKit

final class ActionLink: NSManagedObject, Managed, Duplicatable {
    @NSManaged var name: String
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var schemes: Set<Scheme>
    @NSManaged fileprivate(set) var regexes: [String]
    @NSManaged fileprivate var keyboardsRaw: [Int: Int8]
    var keyboards: [UIKeyboardType] {
        get {
            let keyboards = keyboardsRaw.mapValues({
                if let keyboard = UIKeyboardType(rawValue: Int($0)) { return keyboard }
                log(log: "Unsupported keyboard type: \($0)", type: .error)
                return .default
            })
            return (0 ..< orderedSchemes.maxNodesCount).map({ keyboards[$0] ?? .default })
        }
        set {
            keyboardsRaw = Dictionary(uniqueKeysWithValues: newValue.enumerated().filter({ $0.element != .default })).mapValues({ Int8($0.rawValue) })
        }
    }
    var orderedSchemes: [Scheme] {
        schemes.sorted { $0.name.caseInsensitiveCompare($1.name) == .orderedAscending }
    }
    static var defaultSortDescriptors: [NSSortDescriptor] {
        [NSSortDescriptor(key: #keyPath(name), ascending: true)]
    }

    static func insert(into context: NSManagedObjectContext) -> ActionLink {
        let object = ActionLink(context: context)
        object.id = UUID()
        object.created = .now
        return object
    }

    func removeAllSchemes() {
        schemes.removeAll()
    }

    func insert(_ scheme: Scheme) {
        schemes.insert(scheme)
    }
    
    func remove(_ scheme: Scheme) {
        schemes.remove(scheme)
    }
    
    func reconnectRelationships(to winner: ActionLink) {
        for scheme in schemes {
            if scheme.actionLinks.contains(self) {
                scheme.remove(self)
                scheme.insert(winner)
            }
        }
    }
    
    func updateCreated(_ date: Date) {
        created = date
    }
    
    func markAsDeduplicated() {
        deduplicated = .now
    }

    func setRegexes(_ regexes: [String]) {
        self.regexes = regexes
    }
}
