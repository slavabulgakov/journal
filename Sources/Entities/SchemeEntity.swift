import CoreData

final class SchemeEntity: NSManagedObject, Managed {
    @NSManaged fileprivate(set) var name: String
    @NSManaged fileprivate(set) var url: String
    @NSManaged fileprivate(set) var fields: Set<CustomFieldEntity>

    static func insert(into context: NSManagedObjectContext) -> SchemeEntity {
        SchemeEntity(context: context)
    }

    func change(name: String, url: String) {
        self.name = name
        self.url = url
    }
    
    static var defaultSortDescriptors: [NSSortDescriptor] {
        [NSSortDescriptor(key: #keyPath(name), ascending: true)]
    }
}
