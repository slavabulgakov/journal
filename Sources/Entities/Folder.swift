import CoreData

final class Folder: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var template: Note?
    @NSManaged fileprivate(set) var notes: Set<Note>
    @NSManaged fileprivate(set) var permanentlyDeleted: Date?
    @NSManaged fileprivate(set) var isSystemPrefilled: Bool

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [
            NSSortDescriptor(key: #keyPath(title), ascending: true),
        ]
    }

    static func insert(into context: NSManagedObjectContext) -> Folder {
        let object = Folder(context: context)
        object.id = UUID()
        object.created = .now
        return object
    }

    func reconnectRelationships(to winner: Folder) {
        if let template, template.templateForFolders.contains(self), template.deduplicated == nil {
            template.remove(self)
            template.insert(winner)
        }

        for note in notes where note.deduplicated == nil {
            note.changeFolder(to: winner)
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

    func change(title: String, template: Note?) {
        self.title = title
        self.template = template
    }

    func change(template: Note?) {
        self.template = template
    }

    override func prepareForDeletion() {
        for note in notes {
            note.markAsDeletedByUser()
        }
    }

    func markAsPermanentlyDeleted() {
        permanentlyDeleted = .now
    }
}
