import CoreData

final class Note: NSManagedObject, Managed, Duplicatable, Deletable {
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var deletedByUser: Date?
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var template: Template
    @NSManaged fileprivate(set) var id: UUID

    static func insert(context: NSManagedObjectContext, template: Template) -> Note {
        let object = Note(context: context)
        object.id = UUID()
        object.created = .now
        object.template = template
        return object
    }

    func change(title: String, data: Data) {
        self.title = title
        self.data = data
    }
    
    func changeTemplate(to template: Template) {
        self.template = template
    }

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [NSSortDescriptor(key: #keyPath(created), ascending: false)]
    }
    
    func reconnectRelationships(to winner: Note) {
        if template.notes.contains(self) {
            template.remove(self)
            template.insert(winner)
        }
    }
    
    func updateCreated(_ date: Date) {
        created = date
    }
    
    func markAsDeduplicated() {
        deduplicated = .now
    }

    func markAsDeletedByUser() {
        deletedByUser = .now
    }

    func recoverUserDeletion() {
        deletedByUser = nil
    }
}
