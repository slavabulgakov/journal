import CoreData

enum ID: Hashable {
    case objectID(NSManagedObjectID)
    case uuid(UUID)

    init(_ entity: NSManagedObject?) {
        self = (entity?.objectID).map(ID.objectID) ?? .uuid(UUID())
    }

    static func == (lhs: ID, rhs: ID) -> Bool {
        switch (lhs, rhs) {
        case (.objectID(let lID), .objectID(let rID)):
            return lID == rID
        case (.uuid(let lID), .uuid(let rID)):
            return lID == rID
        default:
            return false
        }
    }

    func hash(into hasher: inout Hasher) {
        switch self {
        case .objectID(let id):
            hasher.combine(id)
        case .uuid(let id):
            hasher.combine(id)
        }
    }
}
