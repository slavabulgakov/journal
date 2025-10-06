import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, EntityListener, ListViewModel {
    enum Content: CustomStringConvertible {
        case folder(Folder)
        case allNotes
        case notes

        var description: String {
            switch self {
            case .folder(let folder): folder.title
            case .allNotes: "All notes"
            case .notes: "Notes"
            }
        }

        var folder: Folder? {
            switch self {
            case .folder(let folder): folder
            case .allNotes, .notes: nil
            }
        }
    }
    let viewContext: NSManagedObjectContext
    let headers: [ListViewHeader] = []
    @Published var content: Content
    var title: String { content.description }
    var entity: Folder? { content.folder }
    private let coordinator: NotesListViewCoordinatorProtocol
    private var cancellables = [AnyCancellable]()

    init(
        content: Content,
        coordinator: NotesListViewCoordinatorProtocol,
        entityListenersManager: EntityListenersManager,
        contextProvider: ContextProvider
    ) {
        viewContext = contextProvider.viewContext
        self.content = content
        self.coordinator = coordinator
        super.init()
        entityListenersManager.add(listener: self).store(in: &cancellables)
    }

    func add() {
        coordinator.addNewNote(to: content.folder, onFinish: coordinator.show)
    }

    func cancel() {
        coordinator.dismiss()
    }

    func updated(_ folder: Folder) {
        content = .folder(folder)
    }

    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    func delete(_ note: Note) {
        run { () throws(JournalError) in
            note.markAsDeletedByUser()
            try viewContext.journal.saveIfNeeded()
        }
    }

    func tap(_ note: Note) {
        coordinator.show(note)
    }

    func makeFetchRequest() -> NSFetchRequest<Note> {
        switch content {
        case .allNotes:
            Note.makeDefaultFetchRequest()
        case .notes:
            Note.makeDefaultFetchRequest(format: "%K == nil", args: #keyPath(Note.folder))
        case .folder(let folder):
            Note.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Note.folder), folder)
        }
    }

    func move(_ note: Note) {
        coordinator.showFolderPicker { pickedFolder in
            let folder: Folder? = switch pickedFolder {
            case .folder(let folder):
                folder
            case .notesFolder:
                nil
            }
            note.changeFolder(to: folder)
            do throws(JournalError) {
                try self.viewContext.journal.saveIfNeeded()
            } catch {
                self.viewContext.rollback()
                self.show(error)
            }
        }
    }
}
