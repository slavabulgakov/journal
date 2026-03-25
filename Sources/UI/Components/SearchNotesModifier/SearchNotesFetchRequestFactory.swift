import CoreData

protocol SearchNotesFetchRequestFactory: Sendable {
    func makeText(viewContext: NSManagedObjectContext) -> String
    func makeFetchRequest(text: String) -> NSFetchRequest<Note>
}

struct SearchAllNotesFetchRequestFactory: SearchNotesFetchRequestFactory {
    func makeText(viewContext: NSManagedObjectContext) -> String {
        "Notes for all folders"
    }

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        Note.makeDefaultFetchRequest(format: "%K CONTAINS[cd] %@", args: #keyPath(Note.content), text.localizedLowercase)
    }
}

struct SearchFolderNotesFetchRequestFactory: SearchNotesFetchRequestFactory {
    let folder: EntityID<Folder>

    func makeText(viewContext: NSManagedObjectContext) -> String {
        let folder = folder.object(from: viewContext)
        return "Notes for \"\(folder.title)\" folder"
    }

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        let predicates = [
            NSPredicate(format: "%K == %@", #keyPath(Note.folder), folder.id),
            NSPredicate(format: "%K CONTAINS[cd] %@", #keyPath(Note.content), text.localizedLowercase),
        ]
        return Note.makeDefaultFetchRequest(predicates)
    }
}

struct SearchNotesFolderFetchRequestFactory: SearchNotesFetchRequestFactory {
    func makeText(viewContext: NSManagedObjectContext) -> String {
        "Notes for \"Notes\" folder"
    }

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        let predicates = [
            NSPredicate(format: "%K == nil", #keyPath(Note.folder)),
            NSPredicate(format: "%K CONTAINS[cd] %@", #keyPath(Note.content), text.localizedLowercase),
        ]
        return Note.makeDefaultFetchRequest(predicates)
    }
}

struct SearchTrashNotesFetchRequestFactory: SearchNotesFetchRequestFactory {
    func makeText(viewContext: NSManagedObjectContext) -> String {
        "Notes for trash notes"
    }

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        let predicates = [
            NSPredicate(format: "%K == nil", #keyPath(Note.deduplicated)),
            NSPredicate(format: "%K != nil", #keyPath(Note.deletedByUser)),
            NSPredicate(format: "%K CONTAINS[cd] %@", #keyPath(Note.content), text.localizedLowercase),
        ]
        return Note.makeBaseFetchRequest(predicates)
    }
}
