import CoreData

final class Note: NSManagedObject, Managed, Duplicatable, Deletable {
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var deletedByUser: Date?
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var templateForFolders: Set<Folder>
    @NSManaged fileprivate(set) var tokens: Set<Token>
    @NSManaged fileprivate(set) var folder: Folder?
    @NSManaged fileprivate(set) var content: String

    static func insert(context: NSManagedObjectContext, folder: Folder?) -> Note {
        let object = Note(context: context)
        object.id = UUID()
        object.created = .now
        object.folder = folder
        return object
    }

    func change(title: String, data: Data, content: String, tokens: [Token]) {
        self.title = title
        self.data = data
        self.content = content

        let unusedTokens = self.tokens.subtracting(tokens)
        for token in unusedTokens where token.notes.count == 1 {
            managedObjectContext?.delete(token)
        }
        self.tokens.removeAll()
        tokens.forEach(insert)
    }
    
    static var defaultSortDescriptors: [NSSortDescriptor] {
        [
            NSSortDescriptor(key: #keyPath(created), ascending: false),
        ]
    }
    
    func reconnectRelationships(to winner: Note) {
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

    func remove(_ token: Token) {
        tokens.remove(token)
    }

    func insert(_ token: Token) {
        tokens.insert(token)
    }

    func changeFolder(to folder: Folder) {
        self.folder = folder
    }
}
