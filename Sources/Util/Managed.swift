import CoreData

protocol Managed: AnyObject, NSFetchRequestResult {
    static var defaultSortDescriptors: [NSSortDescriptor] { get }
    static var defaultPredicate: NSPredicate? { get }
}

extension Managed {
    static var defaultSortDescriptors: [NSSortDescriptor] {
        []
    }

    static var defaultPredicate: NSPredicate? {
        nil
    }

    static func makeBaseFetchRequest(format: String = "", args: CVarArg...) -> NSFetchRequest<Self> {
        let request = NSFetchRequest<Self>(entityName: String(describing: self))
        request.sortDescriptors = defaultSortDescriptors
        if !format.isEmpty {
            request.predicate = NSPredicate(format: format, args)
        }
        return request
    }

    static func makeDefaultFetchRequest(format: String = "", args: CVarArg...) -> NSFetchRequest<Self> {
        let request = makeBaseFetchRequest()
        var predicate = defaultPredicate
        if !format.isEmpty {
            var subpredicates = [NSPredicate(format: format, args)]
            if let predicate {
                subpredicates.append(predicate)
            }
            predicate = NSCompoundPredicate(andPredicateWithSubpredicates: subpredicates)
        }
        request.predicate = predicate
        return request
    }
}
