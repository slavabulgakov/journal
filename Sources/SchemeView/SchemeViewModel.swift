import CoreData
import Combine

final class SchemeViewModel: ObservableObject, EntityListener {
    var entity: SchemeEntity?
    @Published var title: String
    @Published var url: String
    private let back: (()) -> Void
    private let coreData: CoreData
    private var context: NSManagedObjectContext { coreData.viewContext }
    private var cancellable: AnyCancellable?

    init(coreData: CoreData, entity: SchemeEntity?, back: @escaping (()) -> Void) {
        self.entity = entity
        self.coreData = coreData
        title = entity?.name ?? ""
        url = entity?.url ?? ""
        self.back = back
        cancellable = coreData.add(listener: self)
    }

    func save() {
        guard !title.isEmpty && !url.isEmpty else { return }
        let entity: SchemeEntity = self.entity ?? SchemeEntity.insert(into: context)
        entity.change(name: title, url: url)
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("error: \(error)")
            }
        }
        back(())
    }

    func cancel() {
        back(())
    }
    
    func updated(_ entity: SchemeEntity) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        title = entity.name
        url = entity.url
    }
    
    func deleted(_ entity: SchemeEntity) {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
