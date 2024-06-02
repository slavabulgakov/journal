import CoreData

final class Note: NSManagedObject, Managed, Duplicatable, Deletable {
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var deletedByUser: Date?
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var template: Template
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var templateForFolders: Set<Folder>
    @NSManaged fileprivate(set) var folder: Folder?

    static func insert(context: NSManagedObjectContext, folder: Folder?) -> Note {
        let object = Note(context: context)
        object.id = UUID()
        object.created = .now
        object.folder = folder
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
        if let folder, folder.notes.contains(self) {
            folder.remove(self)
            folder.insert(winner)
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

    func remove(_ folder: Folder) {
        templateForFolders.remove(folder)
    }

    func insert(_ folder: Folder) {
        templateForFolders.insert(folder)
    }

    func changeFolder(to folder: Folder) {
        self.folder = folder
    }
}
