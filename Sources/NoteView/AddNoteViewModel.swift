import SwiftUI
import CoreData
import Combine

final class AddNoteViewModel: BaseViewModel, NoteViewModel {
    let navigationBarBackButtonHidden: Bool = false
    let isEditMode = true
    var title: String = ""
    @Published var fields = [FieldViewModel]()
    @Published var viewFields = [ViewField]()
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
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>
    ) {
        self.template = template
        self.context = coreData.viewContext
        self.onAdded = onAdded
        self.dismiss = dismiss
        fieldsViewModel = FieldsViewModel(context, addCustomField: addCustomField, showFile: { _ in })
        super.init()
        fieldsViewModel.$fields.assign(to: &$fields)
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
            try fieldsViewModel.load(data: template.data)
        }
    }

    func fulfillFields() {
        run {
            try fieldsViewModel.fulfill(data: template.data)
        }
    }
}
