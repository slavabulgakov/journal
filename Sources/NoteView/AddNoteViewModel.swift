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
    private let dismiss: (@escaping () -> Void) -> Void
    private let context: NSManagedObjectContext
    
    init(
        coreData: CoreData,
        template: Template,
        onAdded: @escaping (Note) -> Void,
        dismiss: @escaping (@escaping () -> Void) -> Void,
        addActionLink: @escaping () -> AnyPublisher<ActionLinksListItem, Never>
    ) {
        self.template = template
        self.context = coreData.viewContext
        self.onAdded = onAdded
        self.dismiss = dismiss
        fieldsViewModel = FieldsViewModel(context, addActionLink: addActionLink, showFile: { _ in })
        super.init()
        fieldsViewModel.$editFields.assign(to: &$editFields)
    }
    
    func add() {
        fieldsViewModel.add()
    }
    
    func save() {
        run {
            let note = Note.insert(context: context, template: template)
            note.change(title: title, data: try fieldsViewModel.data)
            if context.hasChanges {
                try context.save()
            }
            dismiss({ [weak self] in self?.onAdded(note) })
        }
    }
    
    func edit() {}
    
    func cancel() {
        dismiss({})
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
