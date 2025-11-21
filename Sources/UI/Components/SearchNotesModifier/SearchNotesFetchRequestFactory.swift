import CoreData

protocol SearchNotesFetchRequestFactory: Sendable {
    var text: String { get }
    func makeFetchRequest(text: String) -> NSFetchRequest<Note>
}

struct SearchAllNotesFetchRequestFactory: SearchNotesFetchRequestFactory {
    var text = "Notes for all folders"

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        Note.makeDefaultFetchRequest(format: "%K CONTAINS[cd] %@", args: #keyPath(Note.content), text.localizedLowercase)
    }
}

struct SearchFolderNotesFetchRequestFactory: SearchNotesFetchRequestFactory {
    let folder: NSManagedObjectID
    let folderTitle: String
    var text: String { "Notes for \"\(folderTitle)\" folder" }

    init(_ folder: Folder) {
        self.folder = folder.objectID
        folderTitle = folder.title
    }

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        let predicates = [
            NSPredicate(format: "%K == %@", #keyPath(Note.folder), folder),
            NSPredicate(format: "%K CONTAINS[cd] %@", #keyPath(Note.content), text.localizedLowercase),
        ]
        return Note.makeDefaultFetchRequest(predicates)
    }
}

struct SearchNotesFolderFetchRequestFactory: SearchNotesFetchRequestFactory {
    var text: String { "Notes for \"Notes\" folder" }

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        let predicates = [
            NSPredicate(format: "%K == nil", #keyPath(Note.folder)),
            NSPredicate(format: "%K CONTAINS[cd] %@", #keyPath(Note.content), text.localizedLowercase),
        ]
        return Note.makeDefaultFetchRequest(predicates)
    }
}

struct SearchTrashNotesFetchRequestFactory: SearchNotesFetchRequestFactory {
    var text = "Notes for trash notes"

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        let predicates = [
            NSPredicate(format: "%K == nil", #keyPath(Note.deduplicated)),
            NSPredicate(format: "%K != nil", #keyPath(Note.deletedByUser)),
            NSPredicate(format: "%K CONTAINS[cd] %@", #keyPath(Note.content), text.localizedLowercase),
        ]
        return Note.makeBaseFetchRequest(predicates)
    }
}
