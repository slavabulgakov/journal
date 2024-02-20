import SwiftUI
import CoreData
import Combine

final class EditNoteViewModel: BaseViewModel, NoteViewModel, EntityListener {
    @Published var title: String
    @Published var isEditMode: Bool = false
    @Published var fields = [EditFieldViewModel]()
    @Published var viewFields = [ViewField]()
    var navigationBarBackButtonHidden: Bool { isEditMode }
    private let fieldsViewModel: FieldsViewModel
    private let addActionLink: () -> AnyPublisher<ActionLinksListItem, Never>
    private let context: NSManagedObjectContext
    private var note: Note
    private var cancellable: AnyCancellable?

    init(
        coreData: CoreData,
        note: Note,
        addActionLink: @escaping () -> AnyPublisher<ActionLinksListItem, Never>,
        showFile: @escaping (URL) -> Void
    ) {
        context = coreData.viewContext
        self.note = note
        title = note.title
        self.addActionLink = addActionLink
        fieldsViewModel = FieldsViewModel(context, addActionLink: addActionLink, showFile: showFile)
        super.init()
        cancellable = coreData.add(listener: self)
        fieldsViewModel.$fields.assign(to: &$fields)
        fieldsViewModel.$viewFields.assign(to: &$viewFields)
    }

    func add() {
        fieldsViewModel.add()
    }

    func save() {
        run {
            note.change(title: title, data: try fieldsViewModel.data)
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
            try fieldsViewModel.load(data: note.data)
        }
    }

    func fulfillFields() {
        run {
            try fieldsViewModel.fulfill(data: note.data)
        }
    }

    func updated(_ note: Note) {
        guard note.objectID == self.note.objectID else { return }
        self.note = note
        title = note.title
        loadFields()
    }
    
    func deleted(_ entity: Note) {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
