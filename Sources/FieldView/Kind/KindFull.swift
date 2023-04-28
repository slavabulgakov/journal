import CoreData

enum KindFull: CustomStringConvertible, Hashable {
    case text
    case number
    case custom(CustomFieldEntity)
    case undefined

    init(_ kind: Kind, context: NSManagedObjectContext) {
        switch kind {
        case .text: self = .text
        case .number: self = .number
        case .custom(let name):
            do {
                let fetchRequest = CustomFieldEntity.sortedFetchRequest
                fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(CustomFieldEntity.name), name)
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
        case .custom(let name): return name.name
        case .undefined: return "undefined"
        }
    }
}
