import SwiftUI
import CoreData
import Combine

final class NotesListViewModel: BaseViewModel, EntityListener, ListViewModel {
    let viewContext: NSManagedObjectContext
    let header: ListViewHeader? = nil
    @Published var folder: Folder?
    var title: String { folder?.title ?? "All notes" }
    var entity: Folder? { folder }
    private let coordinator: NotesListViewCoordinatorProtocol
    private var cancellables = [AnyCancellable]()

    init(
        folder: Folder?,
        coordinator: NotesListViewCoordinatorProtocol,
        entityListenersManager: EntityListenersManager,
        contextProvider: ContextProvider
    ) {
        viewContext = contextProvider.viewContext
        self.folder = folder
        self.coordinator = coordinator
        super.init()
        entityListenersManager.add(listener: self).store(in: &cancellables)
    }

    func add() {
        coordinator.addNewNote(to: folder, onFinish: coordinator.show)
    }

    func cancel() {
        coordinator.dismiss()
    }

    func updated(_ folder: Folder) {
        self.folder = folder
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
        if let folder {
            Note.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(Note.folder), folder)
        } else {
            Note.makeDefaultFetchRequest()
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
