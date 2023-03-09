import CoreData
import Combine

final class CustomFieldViewModel: ObservableObject {
    @Published var title: String
    private var entity: CustomFieldEntity?
    private let context: NSManagedObjectContext
    let selectScheme: () -> AnyPublisher<SchemeViewModel, Never>
    private let onSave: () -> Void
    let editScheme: (SchemeViewModel) -> Void
    @Published var schemes = [SchemeViewModel]()
    private var cancellable: AnyCancellable?

    init(context: NSManagedObjectContext, entity: CustomFieldEntity?, selectScheme: @escaping () -> AnyPublisher<SchemeViewModel, Never>, onSave: @escaping () -> Void, editScheme: @escaping (SchemeViewModel) -> Void) {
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
        schemes = entity?.schemes?.compactMap({ $0 as? SchemeEntity }).map({ SchemeViewModel(context: context, entity: $0) }) ?? []
    }

    func addScheme() {
        cancellable = selectScheme().sink(receiveValue: { schemeViewModel in
            self.entity?.addToSchemes(schemeViewModel.entity!)
        })
    }
}
