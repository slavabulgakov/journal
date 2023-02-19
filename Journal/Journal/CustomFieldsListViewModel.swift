import SwiftUI
import CoreData

final class CustomFieldsListViewModel: ListViewModel {
    @Published var items = [CustomFieldViewModel]()
    var isAddButtonVisible: Bool { true }
    var show: (CustomFieldViewModel) -> Void
    var title: String = "CustomFieldsListViewModel"
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext, show: @escaping (CustomFieldViewModel) -> Void) {
        self.context = context
        self.show = show
    }

    func add() {
        show(CustomFieldViewModel(context: context, entity: CustomFieldEntity(context: context), showScheme: { _ in }, showCustomField: { _ in }))
    }

    func fetch() {
        let fetchRequest = CustomFieldEntity.fetchRequest()
        let entities = try! context.fetch(fetchRequest)
        items = entities.map({ CustomFieldViewModel(context: context, entity: $0, showScheme: { _ in }, showCustomField: show) })
    }
}

final class CustomFieldViewModel: ObservableObject, Identifiable, ListItem {
    @Published var title: String
    var showScheme: (SchemeViewModel) -> Void
    var showSchemes: (() -> Void)?
    var showCustomField: ((CustomFieldViewModel) -> Void)?
    var onSave: (() -> Void)?
    private let entity: CustomFieldEntity
    private let context: NSManagedObjectContext
    var id: String {
        title
    }
    var schemes: [SchemeViewModel] {
        entity.schemes?.compactMap({ $0 as? SchemeEntity }).map({ SchemeViewModel(context: context, entity: $0, show: showScheme) }) ?? []
    }

    init(context: NSManagedObjectContext, entity: CustomFieldEntity, showScheme: @escaping (SchemeViewModel) -> Void, showCustomField: @escaping (CustomFieldViewModel) -> Void) {
        title = entity.name ?? ""
        self.entity = entity
        self.showScheme = showScheme
        self.showCustomField = showCustomField
        self.context = context
    }

    func tap() {
        showCustomField?(self)
    }

    func add(_ schemeViewModel: SchemeViewModel) {
        entity.addToSchemes(schemeViewModel.entity!)
    }

    func save() {
        entity.name = title
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("error: \(error)")
            }
        }
        onSave?()
    }
}
