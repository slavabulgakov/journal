import CoreData

protocol Managed: AnyObject, NSFetchRequestResult {
    static var defaultSortDescriptors: [NSSortDescriptor] { get }
}

extension Managed {
    static var defaultSortDescriptors: [NSSortDescriptor] {
        []
    }

    static var sortedFetchRequest: NSFetchRequest<Self> {
        let request = NSFetchRequest<Self>(entityName: String(describing: self))
        request.sortDescriptors = defaultSortDescriptors
        return request
    }
}

extension Managed where Self: Duplicatable {
    static func makeSortedUndeletedFetchRequest(format: String = "", _ args: CVarArg...) -> NSFetchRequest<Self> {
        let request = sortedFetchRequest
        var predicate = NSPredicate(format: "deletedDate == nil")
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
