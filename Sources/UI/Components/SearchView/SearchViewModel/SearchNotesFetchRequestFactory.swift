import CoreData

protocol SearchNotesFetchRequestFactory {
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
    let folder: Folder
    var text: String { "Notes for \"\(folder.title)\" folder" }

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        let predicates = [
            NSPredicate(format: "%K == %@", #keyPath(Note.folder), folder),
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
