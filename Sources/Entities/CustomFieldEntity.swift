import CoreData

final class CustomFieldEntity: NSManagedObject, Managed, Duplicatable {
    @NSManaged var name: String
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var schemes: Set<SchemeEntity>
    var orderedSchemes: [SchemeEntity] {
        schemes.sorted { $0.name.caseInsensitiveCompare($1.name) == .orderedAscending }
    }

    static func insert(into context: NSManagedObjectContext) -> CustomFieldEntity {
        let object = CustomFieldEntity(context: context)
        object.id = UUID()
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

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [NSSortDescriptor(key: #keyPath(name), ascending: true)]
    }
    
    func reconnectRelationships(to winner: CustomFieldEntity) {
        for scheme in schemes {
            if scheme.fields.contains(self) {
                scheme.remove(self)
                scheme.insert(winner)
            }
        }
    }
}
