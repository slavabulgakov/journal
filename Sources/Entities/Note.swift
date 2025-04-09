import CoreData

final class Note: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var deletedByUser: Date?
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var templateForFolders: Set<Folder>
    @NSManaged fileprivate(set) var folder: Folder?
    @NSManaged fileprivate(set) var content: String

    static func insert(context: NSManagedObjectContext, folder: Folder?) -> Note {
        let object = Note(context: context)
        object.id = UUID()
        object.created = .now
        object.folder = folder
        return object
    }

    func change(title: String, data: Data) throws(JournalError) {
        self.title = title
        self.data = data
        let fields = try JournalError.wrap(JSONDecoder().decode([Field].self, from: data)) 
        content = makeContent(title: title, fields: fields)
    }

    static var defaultPredicate: NSPredicate? {
        .init(format: "\(Constants.DuplicatableFieldNames.deduplicated) == nil AND \(#keyPath(Note.deletedByUser)) == nil")
    }

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [
            NSSortDescriptor(key: #keyPath(created), ascending: false),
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

// MARK: - Content
private extension Note {
    private func makeContent(title: String, fields: [Field]) -> String {
        let fieldsContent = fields.map({
            "\($0.title): \(makeContent(from: $0.kind).joined(separator: ", "))"
        })
        .joined(separator: "\n")
        return "\(title)\n\(fieldsContent)"
    }

    private func makeContent(from kind: Field.Kind) -> [String] {
        switch kind {
        case .text(let string), .number(let string), .note(let string):
            [string]
        case .actionLink(_, let variableValues):
            variableValues.map { variable, value in "\(variable): \(value)" }
        case .attachment(let attachment):
            [attachment?.fileName ?? ""]
        case .unsupported:
            [""]
        }
    }
}
