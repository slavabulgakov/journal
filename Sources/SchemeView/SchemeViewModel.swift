import CoreData

final class SchemeViewModel: ObservableObject {
    let entity: SchemeEntity?
    private let context: NSManagedObjectContext
    var id: NSManagedObjectID { entity!.objectID }
    var title: String
    var url: String

    init(context: NSManagedObjectContext, entity: SchemeEntity?) {
        self.context = context
        self.entity = entity
        title = entity?.name ?? ""
        url = entity?.url ?? ""
    }

    func save() {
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
    }
}
