import CoreData

final class ActionLink: NSManagedObject, Managed, Duplicatable {
    enum Keyboard: Int8, CaseIterable, Hashable {
        case `default`
        case url
        case email
        
        var name: String {
            switch self {
            case .default:
                "Default"
            case .url:
                "URL"
            case .email:
                "Email"
            }
        }
    }
    @NSManaged var name: String
    @NSManaged fileprivate(set) var deletedDate: Date?
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var schemes: Set<Scheme>
    @NSManaged fileprivate var keyboardsRaw: [Int: Int8]
    lazy var keyboards: [Int: Keyboard] = keyboardsRaw.compactMapValues(Keyboard.init) {
        didSet {
            keyboardsRaw = keyboards.mapValues(\.rawValue)
        }
    }
    var maxNodesCount: Int {
        var x = 0
        let regex = try! NSRegularExpression(pattern: "<\\d>")
        for scheme in orderedSchemes {
            let url = scheme.url
            x = max(regex.matches(in: url, range: NSRange(location: 0, length: url.count)).count, x)
        }
        return x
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
    
    func markAsDeleted() {
        deletedDate = .now
    }
}
