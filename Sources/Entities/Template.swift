import CoreData

final class Template: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var notes: Set<Note>
    @NSManaged fileprivate(set) var id: UUID
    static let defaultSortDescriptors = [NSSortDescriptor(key: #keyPath(created), ascending: false)]

    static func insert(into context: NSManagedObjectContext) -> Template {
        let object = Template(context: context)
        object.id = UUID()
        object.created = .now
        return object
    }

    func change(title: String, data: Data) {
        self.title = title
        self.data = data
    }
    
    func reconnectRelationships(to winner: Template) {
        for note in notes {
            if note.template == self {
                note.changeTemplate(to: winner)
            }
        }
    }
    
    func updateCreated(_ date: Date) {
        created = date
    }
    
    func markAsDeduplicated() {
        deduplicated = .now
    }
    
    func insert(_ note: Note) {
        notes.insert(note)
    }
    
    func remove(_ note: Note) {
        notes.remove(note)
    }
}
