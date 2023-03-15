import CoreData
import Combine

final class CustomFieldViewModel: ObservableObject {
    @Published var title: String
    private var entity: CustomFieldEntity?
    private let context: NSManagedObjectContext
    let selectScheme: () -> AnyPublisher<SchemeListItem, Never>
    private let onSave: () -> Void
    let editScheme: (SchemeListItem) -> Void
    @Published var schemes = [SchemeListItem]()
    private var cancellable: AnyCancellable?

    init(context: NSManagedObjectContext, entity: CustomFieldEntity?, selectScheme: @escaping () -> AnyPublisher<SchemeListItem, Never>, onSave: @escaping () -> Void, editScheme: @escaping (SchemeListItem) -> Void) {
        title = entity?.name ?? ""
        self.entity = entity
        self.context = context
        self.selectScheme = selectScheme
        self.onSave = onSave
        self.editScheme = editScheme
    }

    func save() {
        let entity = entity ?? CustomFieldEntity(context: context)
        entity.name = title
        self.entity = entity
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
        schemes = entity?.schemes?.compactMap({ $0 as? SchemeEntity }).map(SchemeListItem.init) ?? []
    }

    func addScheme() {
        cancellable = selectScheme().sink(receiveValue: { schemeViewModel in
            self.entity?.addToSchemes(schemeViewModel.entity)
        })
    }
}
