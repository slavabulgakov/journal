import SwiftUI
import CoreData
import Combine

final class AddNoteViewModel: BaseViewModel, NoteViewModel {
    let navigationBarBackButtonHidden: Bool = false
    let isEditMode = true
    var title: String = ""
    @Published var editFields = [EditFieldViewModel]()
    @Published var fields = [FieldViewModel]()
    private let fieldsViewModel: FieldsViewModel
    private let template: Template
    private let onAdded: (Note) -> Void
    private let context: NSManagedObjectContext
    private let coordinator: AddNoteViewCoordinator

    init(
        coreData: CoreData,
        template: Template,
        onAdded: @escaping (Note) -> Void,
        coordinator: AddNoteViewCoordinator
    ) {
        self.template = template
        self.context = coreData.viewContext
        self.onAdded = onAdded
        self.coordinator = coordinator
        fieldsViewModel = FieldsViewModel(context, addActionLink: coordinator.addActionLink, showFile: { _ in })
        super.init()
        fieldsViewModel.$editFields.assign(to: &$editFields)
    }
    
    func add() {
        fieldsViewModel.add()
    }
    
    @MainActor
    func save() {
        run {
            let note = Note.insert(context: context, template: template)
            note.change(title: title, data: try fieldsViewModel.data)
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
        run {
            try fieldsViewModel.loadFields(data: template.data)
        }
    }

    func loadEditFields() {
        run {
            try fieldsViewModel.loadEditFields(data: template.data)
        }
    }
}
