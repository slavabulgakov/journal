import CoreData

enum FullKind: CustomStringConvertible, Hashable {
    case text
    case number
    case note
    case custom(CustomFieldEntity)
    case attachment
    case undefined

    init(_ kind: Kind, context: NSManagedObjectContext) {
        switch kind {
        case .text: self = .text
        case .number: self = .number
        case .note: self = .note
        case .attachment: self = .attachment
        case .custom(let id, _):
            self = Self.fetchKindContent(context, idFieldName: #keyPath(CustomFieldEntity.id), id: id, wrapInKindFull: FullKind.custom)
        }
    }
    
    private static func fetchKindContent<T: Managed>(_ context: NSManagedObjectContext, idFieldName: String, id: UUID, wrapInKindFull: (T) -> FullKind) -> FullKind {
        do {
            let fetchRequest = T.sortedFetchRequest
            fetchRequest.predicate = NSPredicate(format: "%K == %@", idFieldName, id as CVarArg)
            let entity = try context.fetch(fetchRequest).first.unwrap()
            return wrapInKindFull(entity)
        } catch {
            return .undefined
        }
    }

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
        case .note: return "note"
        case .custom(let entity): return entity.name
        case .attachment: return "attachment"
        case .undefined: return "undefined"
        }
    }
}
