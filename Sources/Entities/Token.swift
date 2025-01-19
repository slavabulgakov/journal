import CoreData

final class Token: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var deduplicated: Date?
    
    @NSManaged fileprivate(set) var word: String
    @NSManaged fileprivate(set) var notes: Set<Note>

    static func findOrCreate(word: String, context: NSManagedObjectContext) -> Token {
        let predicate = NSPredicate(format: "%K ==[n] %@", #keyPath(Token.word), word)
        return findOrCreate(in: context, matching: predicate, configure: { object in
            object.id = UUID()
            object.created = .now
            object.word = word
        })
    }

    func reconnectRelationships(to winner: Token) {
        for note in notes {
            if note.tokens.contains(self) {
                note.remove(self)
                note.insert(winner)
            }
        }
    }

    func updateCreated(_ date: Date) {
        created = date
    }

    func markAsDeduplicated() {
        deduplicated = .now
    }
}