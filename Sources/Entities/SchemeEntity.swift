import CoreData

final class SchemeEntity: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var deletedDate: Date?
    @NSManaged fileprivate(set) var name: String
    @NSManaged fileprivate(set) var url: String
    @NSManaged fileprivate(set) var fields: Set<CustomFieldEntity>
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    static var defaultSortDescriptors: [NSSortDescriptor] {
        [NSSortDescriptor(key: #keyPath(name), ascending: true)]
    }

    static func insert(into context: NSManagedObjectContext) -> SchemeEntity {
        let object = SchemeEntity(context: context)
        object.id = UUID()
        object.created = .now
        return object
    }

    func change(name: String, url: String) {
        self.name = name
        self.url = url
    }
    
    func insert(_ field: CustomFieldEntity) {
        fields.insert(field)
    }
    
    func remove(_ field: CustomFieldEntity) {
        fields.remove(field)
    }
    
    func reconnectRelationships(to winner: SchemeEntity) {
        for field in fields {
            if field.schemes.contains(self) {
                field.remove(self)
                field.insert(winner)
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
