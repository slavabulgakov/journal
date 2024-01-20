import CoreData

final class TemplateEntity: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var deletedDate: Date?
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var notes: Set<NoteEntity>
    @NSManaged fileprivate(set) var id: UUID
    static let defaultSortDescriptors = [NSSortDescriptor(key: #keyPath(created), ascending: false)]

    static func insert(into context: NSManagedObjectContext) -> TemplateEntity {
        let object = TemplateEntity(context: context)
        object.id = UUID()
        object.created = .now
        return object
    }

    func change(title: String, data: Data) {
        self.title = title
        self.data = data
    }
    
    func reconnectRelationships(to winner: TemplateEntity) {
        for note in notes {
            if note.template == self {
                note.changeTemplate(to: winner)
            }
        }
    }
    
    func updateCreated(_ date: Date) {
        created = date
    }
    
    func markAsDeleted() {
        deletedDate = .now
    }
    
    func insert(_ note: NoteEntity) {
        notes.insert(note)
    }
    
    func remove(_ note: NoteEntity) {
        notes.remove(note)
    }
}
