import CoreData

final class CustomFieldEntity: NSManagedObject, Managed {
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

    func add(_ scheme: SchemeEntity) {
        schemes.insert(scheme)
    }

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [NSSortDescriptor(key: #keyPath(name), ascending: true)]
    }
}
