import CoreData

protocol SearchNotesFetchRequestFactory: Sendable {
    var text: String { get }
    var isAllNotesFolder: Bool { get }
    func makeFetchRequest(text: String) -> NSFetchRequest<Note>
}

struct SearchAllNotesFetchRequestFactory: SearchNotesFetchRequestFactory {
    var text = "Notes for all folders"
    var isAllNotesFolder = true

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        Note.makeDefaultFetchRequest(format: "%K CONTAINS[cd] %@", args: #keyPath(Note.content), text.localizedLowercase)
    }
}

struct SearchRealFolderFetchRequestFactory: SearchNotesFetchRequestFactory {
    let folderTitle: String
    let folder: EntityID<Folder>
    var text: String { "Notes for \"\(folderTitle)\" folder" }
    var isAllNotesFolder = false

    init(_ folder: EntityID<Folder>, contextProvider: ContextProvider) {
        self.folder = folder
        folderTitle = folder.object(from: contextProvider.viewContext).title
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
    var text: String { "Notes for \"Notes\" folder" }
    var isAllNotesFolder = false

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
    var isAllNotesFolder = false

    func makeFetchRequest(text: String) -> NSFetchRequest<Note> {
        let predicates = [
            NSPredicate(format: "%K == nil", #keyPath(Note.deduplicated)),
            NSPredicate(format: "%K != nil", #keyPath(Note.deletedByUser)),
            NSPredicate(format: "%K CONTAINS[cd] %@", #keyPath(Note.content), text.localizedLowercase),
        ]
        return Note.makeBaseFetchRequest(predicates)
    }
}
