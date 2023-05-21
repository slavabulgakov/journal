import CoreData

final class NoteEntity: NSManagedObject, Managed {
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var template: TemplateEntity

    static func insert(context: NSManagedObjectContext, template: TemplateEntity) -> NoteEntity {
        let object = NoteEntity(context: context)
        object.created = Date()
        object.template = template
        return object
    }

    func change(title: String, data: Data) {
        self.title = title
        self.data = data
    }

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [NSSortDescriptor(key: #keyPath(created), ascending: false)]
    }
}
