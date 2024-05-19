import Combine
import Foundation

final class EditNoteViewModelOperation: NoteViewModelOperation, EntityListener, ObservableObject {
    var isEditMode = CurrentValueSubject<Bool, Never>(false)
    var title: String { note.title }
    var entity: Note? { note }
    var data: Data? { note.data }
    var noteDidUpdate: (() -> Void)?
    private let coordinator: EditNoteViewCoordinator
    private var note: Note
    private var cancellable: AnyCancellable?

    init(coreData: CoreData, note: Note, coordinator: EditNoteViewCoordinator) {
        self.note = note
        self.coordinator = coordinator
        cancellable = coreData.add(listener: self)
    }

    func updated(_ entity: Note) {
        self.note = entity
        noteDidUpdate?()
    }

    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    func edit() {
        isEditMode.value = true
    }

    func save() -> Note {
        isEditMode.value = false
        return note
    }

    func cancel() {
        isEditMode.value = false
    }

    func addActionLink() -> AnyPublisher<ActionLinksListItem, Never> {
        coordinator.addActionLink()
    }

    func showFile(_ url: URL) -> Void {
        coordinator.showFile(url)
    }
}
