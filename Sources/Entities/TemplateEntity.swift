import CoreData

final class TemplateEntity: NSManagedObject, Managed {
    static let defaultSortDescriptors = [NSSortDescriptor(key: #keyPath(created), ascending: false)]
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var notes: Set<NoteEntity>
    var orderedNotes: [NoteEntity] {
        notes.sorted(by: { $0.created > $1.created })
    }

    static func insert(into context: NSManagedObjectContext) -> TemplateEntity {
        let object = TemplateEntity(context: context)
        object.created = Date()
        return object
    }

    func change(title: String, data: Data) {
        self.title = title
        self.data = data
    }
}
