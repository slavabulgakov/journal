import CoreData

enum KindFull: CustomStringConvertible, Hashable {
    case text
    case number
    case note
    case custom(CustomFieldEntity)
    case undefined

    init(_ kind: Kind, context: NSManagedObjectContext) {
        switch kind {
        case .text: self = .text
        case .number: self = .number
        case .note: self = .note
        case .custom(let id):
            do {
                let fetchRequest = CustomFieldEntity.sortedFetchRequest
                fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(CustomFieldEntity.id), id as CVarArg)
                let entity = try context.fetch(fetchRequest).first.unwrap()
                self = .custom(entity)
            } catch {
                self = .undefined
            }
        }
    }

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
        case .note: return "note"
        case .custom(let entity): return entity.name
        case .undefined: return "undefined"
        }
    }
}
