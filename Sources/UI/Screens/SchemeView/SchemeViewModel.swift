import CoreData
import Combine

final class SchemeViewModel: ObservableObject, EntityListener {
    var entity: Scheme?
    @Published var title: String
    @Published var urlPattern: String
    private let coreData: CoreData
    private var context: NSManagedObjectContext { coreData.viewContext }
    private var cancellable: AnyCancellable?
    private var coordinator: BaseModalCoordinator<Void>

    @MainActor
    init(_ coreData: CoreData, entity: Scheme?, coordinator: BaseModalCoordinator<Void>) {
        self.entity = entity
        self.coreData = coreData
        title = entity?.name ?? ""
        urlPattern = entity?.urlPattern ?? ""
        self.coordinator = coordinator
        cancellable = coreData.add(listener: self)
    }

    func save() {
        guard !title.isEmpty && !urlPattern.isEmpty else { return }
        let entity: Scheme = self.entity ?? Scheme.insert(into: context)
        entity.change(name: title, urlPattern: urlPattern)
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("error: \(error)")
            }
            coordinator.dismissAndReturn(Void())
        } else {
            coordinator.dismiss()
        }
    }

    func cancel() {
        coordinator.dismiss()
    }
    
    func updated(_ entity: Scheme) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        title = entity.name
        urlPattern = entity.urlPattern
    }
    
    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
