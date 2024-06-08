import CoreData
import Combine

final class SchemeViewModel: ObservableObject, EntityListener {
    var entity: Scheme?
    @Published var title: String
    @Published var url: String
    private let coreData: CoreData
    private var context: NSManagedObjectContext { coreData.viewContext }
    private var cancellable: AnyCancellable?
    private var coordinator: SchemeViewCoordinator

    @MainActor
    init(_ coreData: CoreData, entity: Scheme?, coordinator: SchemeViewCoordinator) {
        self.entity = entity
        self.coreData = coreData
        title = entity?.name ?? ""
        url = entity?.url ?? ""
        self.coordinator = coordinator
        cancellable = coreData.add(listener: self)
    }

    func save() {
        guard !title.isEmpty && !url.isEmpty else { return }
        let entity: Scheme = self.entity ?? Scheme.insert(into: context)
        entity.change(name: title, url: url)
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("error: \(error)")
            }
            coordinator.dismiss(saved: true)
        } else {
            coordinator.dismiss(saved: false)
        }
    }

    func cancel() {
        coordinator.dismiss(saved: false)
    }
    
    func updated(_ entity: Scheme) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        title = entity.name
        url = entity.url
    }
    
    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
