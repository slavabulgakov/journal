import CoreData

@MainActor
protocol NotesListViewStrategy {
    var shouldCreateNewNote: Bool { get }
    var fetchRequest: NSFetchRequest<Note> { get }
    var folder: Folder? { get }
    func tap(_ note: Note)
}
