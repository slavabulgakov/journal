import CoreData

final class Note: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var deletedByUser: Date?
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var edited: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var subtitle: String
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var templateForFolders: Set<Folder>
    @NSManaged fileprivate(set) var folder: Folder?
    @NSManaged fileprivate(set) var content: String

    var fields: [Field] {
        get throws(JournalError) {
            try JournalError.wrap(JSONDecoder().decode([Field].self, from: data))
        }
    }

    static func insert(into context: NSManagedObjectContext, folder: Folder?) -> Note {
        let object = Note(context: context)
        object.id = UUID()
        let created = Date.now
        object.created = created
        object.edited = created
        object.folder = folder
        return object
    }

    func change(data: Data) throws(JournalError) {
        self.data = data
        let fields = try JournalError.wrap(JSONDecoder().decode([Field].self, from: data))
        guard let firstField = fields.first else {
            throw .expected(localizedDescription: "There should be at least one field.")
        }
        title = firstField.kind.description
        content = makeContent(fields: fields)
        edited = .now
        let date = "\(edited.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year()))"
        if let secondField = fields[safe: 1] {
            subtitle = "\(date) \(secondField.kind)"
        } else {
            subtitle = "\(date) No additional fields"
        }
    }

    static var defaultPredicate: NSPredicate? {
        .init(format: "\(Constants.DuplicatableFieldNames.deduplicated) == nil AND \(#keyPath(Note.deletedByUser)) == nil")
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
