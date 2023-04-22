import CoreData

final class SchemeViewModel: ObservableObject {
    let entity: SchemeEntity?
    private let context: NSManagedObjectContext
    var title: String
    var url: String
    private let back: (()) -> Void

    init(context: NSManagedObjectContext, entity: SchemeEntity?, back: @escaping (()) -> Void) {
        self.context = context
        self.entity = entity
        title = entity?.name ?? ""
        url = entity?.url ?? ""
        self.back = back
    }

    func save() {
        guard !title.isEmpty && !url.isEmpty else { return }
        let entity: SchemeEntity = self.entity ?? SchemeEntity(context: context)
        entity.name = title
        entity.url = url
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
}
