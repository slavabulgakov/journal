import SwiftUI
import CoreData
import Combine

final class TemplateViewModel: BaseViewModel, EntityListener {
    @Published var editFields = [EditFieldViewModel]()
    @Published var title: String
    private let fieldsViewModel: FieldsViewModel
    private let addActionLink: () -> AnyPublisher<ActionLinksListItem, Never>
    private let onEdited: (Template) -> Void
    private let back: (@escaping () -> Void) -> Void
    private let coreData: CoreData
    private(set) var entity: Template?
    private var cancellable: AnyCancellable?
    private var context: NSManagedObjectContext { coreData.viewContext }

    @MainActor
    init(
        coreData: CoreData,
        entity: Template?,
        onEdited: @escaping (Template) -> Void,
        back: @escaping (@escaping () -> Void) -> Void,
        addActionLink: @escaping () -> AnyPublisher<ActionLinksListItem, Never>
    ) {
        self.coreData = coreData
        title = entity?.title ?? ""
        self.entity = entity
        self.onEdited = onEdited
        self.back = back
        self.addActionLink = addActionLink
        fieldsViewModel = FieldsViewModel(coreData.viewContext, addActionLink: addActionLink, showFile: { _ in })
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
            back({
                self.onEdited(entity)
            })
        }
    }
    
    func cancel() {
        back({})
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
