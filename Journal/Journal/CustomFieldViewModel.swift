import CoreData

final class CustomFieldViewModel: ObservableObject, Identifiable, ListItem {
    @Published var title: String
    private let entity: CustomFieldEntity
    private let context: NSManagedObjectContext
    let onShowSchemes: (CustomFieldViewModel) -> Void
    private let onSave: () -> Void
    var id: String {
        title
    }
    var schemes: [SchemeViewModel] {
        entity.schemes?.compactMap({ $0 as? SchemeEntity }).map({ SchemeViewModel(context: context, entity: $0) }) ?? []
    }

    init(context: NSManagedObjectContext, entity: CustomFieldEntity, onShowSchemes: @escaping (CustomFieldViewModel) -> Void, onSave: @escaping () -> Void) {
        title = entity.name ?? ""
        self.entity = entity
        self.context = context
        self.onShowSchemes = onShowSchemes
        self.onSave = onSave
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
        onSave()
    }

    func showSchemes() {
        onShowSchemes(self)
    }
}
