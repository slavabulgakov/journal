import CoreData

protocol Managed: AnyObject, NSFetchRequestResult {
    static var defaultSortDescriptors: [NSSortDescriptor] { get }
    static var defaultPredicate: NSPredicate { get }
}

extension Managed {
    static var defaultSortDescriptors: [NSSortDescriptor] {
        []
    }

    static var defaultPredicate: NSPredicate {
        .init()
    }

    static func makeDefaultFetchRequest(format: String = "", args: CVarArg...) -> NSFetchRequest<Self> {
        let request = NSFetchRequest<Self>(entityName: String(describing: self))
        request.sortDescriptors = defaultSortDescriptors
        var predicate = defaultPredicate
        if !format.isEmpty {
            predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
                predicate,
                NSPredicate(format: format, args)
            ])
        }
        request.predicate = predicate
        return request
    }
}
