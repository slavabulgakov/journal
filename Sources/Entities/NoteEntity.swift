import CoreData

final class NoteEntity: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var deletedDate: Date?
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var template: TemplateEntity
    @NSManaged fileprivate(set) var id: UUID

    static func insert(context: NSManagedObjectContext, template: TemplateEntity) -> NoteEntity {
        let object = NoteEntity(context: context)
        object.id = UUID()
        object.created = .now
        object.template = template
        return object
    }

    func change(title: String, data: Data) {
        self.title = title
        self.data = data
    }
    
    func changeTemplate(to: TemplateEntity) {
        self.template = template
    }

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [NSSortDescriptor(key: #keyPath(created), ascending: false)]
    }
    
    func reconnectRelationships(to winner: NoteEntity) {
        if template.notes.contains(self) {
            template.remove(self)
            template.insert(winner)
        }
    }
    
    func updateCreated(_ date: Date) {
        created = date
    }
    
    func markAsDeleted() {
        deletedDate = .now
    }
}
