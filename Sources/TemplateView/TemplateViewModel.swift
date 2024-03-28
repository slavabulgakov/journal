import SwiftUI
import CoreData
import Combine

final class TemplateViewModel: BaseViewModel, EntityListener {
    @Published var editFields = [EditFieldViewModel]()
    @Published var title: String
    private let fieldsViewModel: FieldsViewModel
    private let onEdited: (Template) -> Void
    private let coreData: CoreData
    private let coordinator: TemplateViewCoordinator
    private(set) var entity: Template?
    private var cancellable: AnyCancellable?
    private var context: NSManagedObjectContext { coreData.viewContext }

    @MainActor
    init(
        coreData: CoreData,
        entity: Template?,
        onEdited: @escaping (Template) -> Void,
        coordinator: TemplateViewCoordinator
    ) {
        self.coreData = coreData
        title = entity?.title ?? ""
        self.entity = entity
        self.onEdited = onEdited
        self.coordinator = coordinator
        fieldsViewModel = FieldsViewModel(coreData.viewContext, addActionLink: coordinator.addActionLink, showFile: { _ in })
        super.init()
        cancellable = coreData.add(listener: self)
        fieldsViewModel.$editFields.assign(to: &$editFields)
    }

    func add() {
        fieldsViewModel.add()
    }

    func save() {
        run {
            let entity = self.entity ?? Template.insert(into: context)
            entity.change(title: title, data: try fieldsViewModel.data)
            self.entity = entity
            if context.hasChanges {
                try annotateError(context.save())
            }
            coordinator.back({
                self.onEdited(entity)
            })
        }
    }
    
    func cancel() {
        coordinator.back({})
    }

    func loadFields() {
        guard let data = entity?.data else { return }
        run {
            try fieldsViewModel.loadFields(data: data)
        }
    }
    
    func updated(_ entity: Template) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        title = entity.title
        loadFields()
    }
    
    func deleted(_ entity: Template) {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
