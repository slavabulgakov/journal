import CoreData

final class Token: NSManagedObject, Managed, Duplicatable {
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var deduplicated: Date?
    
    @NSManaged fileprivate(set) var token: String
    @NSManaged fileprivate(set) var notes: Set<Note>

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