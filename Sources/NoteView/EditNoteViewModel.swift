import SwiftUI
import CoreData
import Combine

final class EditNoteViewModel: BaseViewModel, NoteViewModel, EntityListener {
    @Published var title: String
    @Published var isEditMode: Bool = false
    @Published var editFields = [EditFieldViewModel]()
    @Published var fields = [FieldViewModel]()
    var navigationBarBackButtonHidden: Bool { isEditMode }
    var entity: Note? { note }
    private let context: NSManagedObjectContext
    private let coordinator: EditNoteViewCoordinator
    private var note: Note
    private var cancellable: AnyCancellable?

    @MainActor
    init(
        coreData: CoreData,
        note: Note,
        coordinator: EditNoteViewCoordinator
    ) {
        context = coreData.viewContext
        self.note = note
        title = note.title
        self.coordinator = coordinator
        super.init()
        cancellable = coreData.add(listener: self)
    }

    func add() {
        editFields.append(EditFieldViewModel(context: context, addActionLink: coordinator.addActionLink, delete: { [weak self] in
            self?.delete(item: $0)
        }))
    }

    func save() {
        run {
            note.change(title: title, data: try makeData())
            if context.hasChanges {
                try context.save()
            }
            isEditMode.toggle()
        }
    }

    func edit() {
        isEditMode.toggle()
    }
    
    func cancel() {
        if context.hasChanges {
            context.rollback()
        }
        loadFields()
        isEditMode.toggle()
    }

    func loadFields() {
        run {
            fields = try JSONDecoder().decode([Field].self, from: note.data).map({ FieldViewModel($0, context: context, showFile: coordinator.showFile) })
        }
    }

    func loadEditFields() {
        run {
            editFields = try JSONDecoder().decode([Field].self, from: note.data).map({
                try EditFieldViewModel(
                    field: $0,
                    context: context,
                    addActionLink: coordinator.addActionLink,
                    delete: { [weak self] in
                        self?.delete(item: $0)
                    }
                )
            })
        }
    }

    func updated(_ note: Note) {
        guard note.objectID == self.note.objectID else { return }
        self.note = note
        title = note.title
        loadFields()
    }
    
    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    private func delete(item: EditFieldViewModel) {
        editFields.removeAll(where: { $0.id == item.id })
    }

    private func makeData() throws -> Data {
        try JSONEncoder().encode(editFields.map(Field.init))
    }
}
