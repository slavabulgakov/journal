import CoreData

final class Scheme: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var name: String
    @NSManaged fileprivate(set) var urlPattern: String
    @NSManaged fileprivate(set) var actionLinks: Set<ActionLink>
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    static var defaultSortDescriptors: [NSSortDescriptor] {
        [NSSortDescriptor(key: #keyPath(name), ascending: true)]
    }

    static func insert(into context: NSManagedObjectContext) -> Scheme {
        let object = Scheme(context: context)
        object.id = UUID()
        object.created = .now
        return object
    }

    func change(name: String, urlPattern: String) {
        self.name = name
        self.urlPattern = urlPattern
    }
    
    func insert(_ actionLink: ActionLink) {
        actionLinks.insert(actionLink)
    }
    
    func remove(_ actionLink: ActionLink) {
        actionLinks.remove(actionLink)
    }
    
    func reconnectRelationships(to winner: Scheme) {
        for actionLink in actionLinks {
            if actionLink.schemes.contains(self) {
                actionLink.remove(self)
                actionLink.insert(winner)
            }
        }
    }
    
    func updateCreated(_ date: Date) {
        created = date
    }
    
    func markAsDeduplicated() {
        deduplicated = .now
    }
}
