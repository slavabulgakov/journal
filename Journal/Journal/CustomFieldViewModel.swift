import CoreData
import Combine

final class CustomFieldViewModel: ObservableObject, Identifiable, ListItem {
    @Published var title: String
    private let entity: CustomFieldEntity
    private let context: NSManagedObjectContext
    let selectScheme: () -> AnyPublisher<SchemeViewModel, Never>
    private let onSave: () -> Void
    let editScheme: (SchemeViewModel) -> Void
    var id: NSManagedObjectID { entity.objectID }
    @Published var schemes = [SchemeViewModel]()
    private var cancellable: AnyCancellable?

    init(context: NSManagedObjectContext, entity: CustomFieldEntity, selectScheme: @escaping () -> AnyPublisher<SchemeViewModel, Never>, onSave: @escaping () -> Void, editScheme: @escaping (SchemeViewModel) -> Void) {
        title = entity.name ?? ""
        self.entity = entity
        self.context = context
        self.selectScheme = selectScheme
        self.onSave = onSave
        self.editScheme = editScheme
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

    func fetch() {
        schemes = entity.schemes?.compactMap({ $0 as? SchemeEntity }).map({ SchemeViewModel(context: context, entity: $0) }) ?? []
    }

    func addScheme() {
        cancellable = selectScheme().sink(receiveValue: { schemeViewModel in
            self.entity.addToSchemes(schemeViewModel.entity!)
        })
    }
}
