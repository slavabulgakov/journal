import CoreData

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
