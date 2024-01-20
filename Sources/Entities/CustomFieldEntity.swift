import CoreData

final class CustomFieldEntity: NSManagedObject, Managed, Duplicatable {
    @NSManaged var name: String
    @NSManaged fileprivate(set) var deletedDate: Date?
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var schemes: Set<SchemeEntity>
    var orderedSchemes: [SchemeEntity] {
        schemes.sorted { $0.name.caseInsensitiveCompare($1.name) == .orderedAscending }
    }
    static var defaultSortDescriptors: [NSSortDescriptor] {
        [NSSortDescriptor(key: #keyPath(name), ascending: true)]
    }

    static func insert(into context: NSManagedObjectContext) -> CustomFieldEntity {
        let object = CustomFieldEntity(context: context)
        object.id = UUID()
        object.created = .now
        return object
    }

    func removeAllSchemes() {
        schemes.removeAll()
    }

    func insert(_ scheme: SchemeEntity) {
        schemes.insert(scheme)
    }
    
    func remove(_ scheme: SchemeEntity) {
        schemes.remove(scheme)
    }
    
    func reconnectRelationships(to winner: CustomFieldEntity) {
        for scheme in schemes {
            if scheme.fields.contains(self) {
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
