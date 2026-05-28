import CoreData

final class PhoneNumber: NSManagedObject, Managed {
    struct Note {
        var id: UUID
        var title: String
    }
    static var defaultSortDescriptors: [NSSortDescriptor] {
        [
            NSSortDescriptor(key: #keyPath(number), ascending: true),
        ]
    }
    @NSManaged fileprivate(set) var edited: Date
    @NSManaged fileprivate(set) var notesRaw: [[String: String]]
    @NSManaged fileprivate(set) var number: Int64
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var isRemoved: Bool

    var notes: [Note] {
        let result = notesRaw.compactMap { rawNote -> Note? in
            guard
                let (rawID, title) = rawNote.first,
                let id = UUID(uuidString: rawID)
            else {
                return nil
            }
            return Note(id: id, title: title)
        }
        assert2(notesRaw.count == result.count, "Some notes are missing")
        return result
    }

    func updateNotes(_ newValue: [PhoneNumber.Note]) -> Bool {
        notesRaw = newValue.map({ [$0.id.uuidString: $0.title] })
        let newTitle = newValue.last?.title ?? ""
        if title != newTitle || isRemoved != newValue.isEmpty {
            title = newTitle
            isRemoved = newValue.isEmpty
            edited = .now
            return true
        }
        return false
    }

    static func insert(into context: NSManagedObjectContext, number: Int64) -> PhoneNumber {
        let object = PhoneNumber(context: context)
        let created = Date.now
        object.edited = created
        object.notesRaw = []
        object.number = number
        object.title = ""
        object.isRemoved = false
        return object
    }
}
