import CoreData

final class Note: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var deletedByUser: Date? // The date when the note was moved to the Trash folder
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var edited: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var subtitle: String
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var templateForFolders: Set<Folder>
    @NSManaged fileprivate(set) var folder: Folder?
    @NSManaged fileprivate(set) var content: String
    @NSManaged fileprivate(set) var isSystemPrefilled: Bool
    @NSManaged fileprivate(set) var permanentlyDeleted: Date?

    static func insert(into context: NSManagedObjectContext, folder: Folder?) -> Note {
        let object = Note(context: context)
        object.id = UUID()
        let created = Date.now
        object.created = created
        object.edited = created
        object.folder = folder
        return object
    }

    static func activeNotesCount(in context: NSManagedObjectContext) throws(JournalError) -> Int {
        let request = makeBaseFetchRequest([
            NSPredicate(format: "\(#keyPath(deduplicated)) == nil"),
            NSPredicate(format: "\(#keyPath(permanentlyDeleted)) == nil"),
        ])
        return try context.journal.count(for: request)
    }

    func change(_ fields: Fields) {
        data = fields.data
        title = fields.first.kind.description
        content = makeContent(fields: fields.fullArray)
        edited = .now
        let date = edited.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year())
        if let secondField = fields.fullArray[safe: 1] {
            subtitle = "\(date) \(secondField.kind)"
        } else {
            subtitle = "\(date) No additional fields"
        }
    }

    static var defaultPredicate: NSPredicate? {
        NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "\(#keyPath(Note.deduplicated)) == nil"),
            NSPredicate(format: "\(#keyPath(Note.permanentlyDeleted)) == nil"),
            NSPredicate(format: "\(#keyPath(Note.deletedByUser)) == nil"),
        ])
    }

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [
            NSSortDescriptor(key: #keyPath(edited), ascending: false),
        ]
    }
    
    func reconnectRelationships(to winner: Note) {
        for folder in templateForFolders where folder.deduplicated == nil {
            folder.change(template: winner)
        }

        if let folder, folder.notes.contains(self), folder.deduplicated == nil {
            folder.remove(self)
            folder.insert(winner)
        }
    }
    
    func updateCreated(_ date: Date) {
        created = date
        edited = date
    }
    
    func markAsDeduplicated() {
        deduplicated = .now
    }

    func markAsDeletedByUser() {
        deletedByUser = .now
    }

    func markAsPermanentlyDeleted() {
        permanentlyDeleted = .now
    }

    func markAsSystemPrefilled() {
        isSystemPrefilled = true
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

    func changeFolder(to folder: Folder?) {
        self.folder = folder
    }

    struct Fields {
        let first: Field
        let fullArray: [Field]
        let data: Data

        init(from fields: [Field]) throws(JournalError) {
            let filledFields = fields.filter { !$0.kind.isEmpty }
            guard let first = filledFields.first else {
                throw .expected(localizedDescription: "Cannot save an empty note. Please fill at least one field.")
            }
            self.first = first
            fullArray = filledFields
            data = try JSONEncoder().journal.encode(filledFields)
        }
    }
}

// MARK: - Content
private extension Note {
    private func makeContent(fields: [Field]) -> String {
        fields.map({
            "\($0.title): \($0.kind)"
        })
        .joined(separator: "\n")
    }
}
