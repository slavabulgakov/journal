import SwiftUI
import CoreData
import Combine

final class AddNoteViewModel: BaseViewModel, NoteViewModel {
    let navigationBarBackButtonHidden: Bool = false
    let isEditMode = true
    var title: String = ""
    @Published var editFields = [EditFieldViewModel]()
    let fields = [FieldViewModel]()
    private let folder: Folder
    private let onAdded: (Note) -> Void
    private let context: NSManagedObjectContext
    private let coordinator: AddNoteViewCoordinator

    init(
        coreData: CoreData,
        folder: Folder,
        onAdded: @escaping (Note) -> Void,
        coordinator: AddNoteViewCoordinator
    ) {
        self.folder = folder
        self.context = coreData.viewContext
        self.onAdded = onAdded
        self.coordinator = coordinator
        super.init()
    }
    
    func add() {
        editFields.append(EditFieldViewModel(context: context, addActionLink: coordinator.addActionLink, delete: { [weak self] in
            self?.delete(item: $0)
        }))
    }
    
    @MainActor
    func save() {
        run {
            let note = Note.insert(context: context, folder: folder)
            note.change(title: title, data: try makeData())
            if context.hasChanges {
                try context.save()
            }
            coordinator.dismiss({ [weak self] in self?.onAdded(note) })
        }
    }

    func edit() {}
    
    @MainActor 
    func cancel() {
        coordinator.dismiss({})
    }
    
    func loadFields() {
    }

    func loadEditFields() {
        run {
            guard let data = folder.template?.data else {
                editFields = []
                return
            }
            editFields = try JSONDecoder().decode([Field].self, from: data).map({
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

    private func delete(item: EditFieldViewModel) {
        editFields.removeAll(where: { $0.id == item.id })
    }

    private func makeData() throws -> Data {
        try JSONEncoder().encode(editFields.map(Field.init))
    }
}
