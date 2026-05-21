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

    /// Получает все записи потому что не использует дефолтный предикат (defaultPredicate), в отличии от makeDefaultFetchRequest.
    /// - Parameters:
    ///   - format: The format string for the new predicate.
    ///   - args: The arguments to substitute into predicateFormat.
    /// - Returns: NSFetchRequest
    static func makeBaseFetchRequest(format: String = "", args: CVarArg...) -> NSFetchRequest<Self> {
        let predicates = format.isEmpty ? [] : [NSPredicate(format: format, args)]
        return makeBaseFetchRequest(predicates)
    }

    static func makeBaseFetchRequest(_ predicates: [NSPredicate]) -> NSFetchRequest<Self> {
        let request = NSFetchRequest<Self>(entityName: String(describing: self))
        request.sortDescriptors = defaultSortDescriptors
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        return request
    }
    
    /// Получает записи которые удовлетворяют предикату defaultPredicate. Например, для Note, который соответстует Duplicatable & Deletable будут
    /// отфильтрованы  дупликаты и удаленные пользователем записи.
    /// - Parameters:
    ///   - format: The format string for the new predicate.
    ///   - args: The arguments to substitute into predicateFormat.
    /// - Returns: NSFetchRequest
    static func makeDefaultFetchRequest(format: String = "", args: CVarArg...) -> NSFetchRequest<Self> {
        let predicates = format.isEmpty ? [] : [NSPredicate(format: format, args)]
        return makeDefaultFetchRequest(predicates)
    }

    static func makeDefaultFetchRequest(_ predicates: [NSPredicate]) -> NSFetchRequest<Self> {
        let request = makeBaseFetchRequest()
        var predicate = defaultPredicate
        if !predicates.isEmpty {
            var subpredicates = predicates
            if let predicate {
                subpredicates.append(predicate)
            }
            predicate = NSCompoundPredicate(andPredicateWithSubpredicates: subpredicates)
        }
        request.predicate = predicate
        return request
    }

    static func makeDictionaryDistinctFetchRequest(propertiesToFetch: [Any], sortDescriptors: [NSSortDescriptor], predicates: [NSPredicate]) -> NSFetchRequest<NSDictionary> {
        let request = NSFetchRequest<NSDictionary>(entityName: String(describing: self))
        request.sortDescriptors = sortDescriptors
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        request.returnsDistinctResults = true
        request.propertiesToFetch = propertiesToFetch
        request.resultType = .dictionaryResultType
        return request
    }

    static func findOrFetch(in context: NSManagedObjectContext, matching predicate: NSPredicate) throws(JournalError) -> Self? {
        if let object = materializedObject(in: context, matching: predicate) {
            return object
        }
        return try fetch(in: context) { request in
            request.predicate = predicate
            request.returnsObjectsAsFaults = false
            request.fetchLimit = 1
        }.first
    }

    static func materializedObject(in context: NSManagedObjectContext, matching predicate: NSPredicate) -> Self? {
        for object in context.registeredObjects where !object.isFault {
            guard let result = object as? Self, predicate.evaluate(with: result) else { continue }
            return result
        }
        return nil
    }

    static func fetch(in context: NSManagedObjectContext, configurationBlock: (NSFetchRequest<Self>) -> ()) throws(JournalError) -> [Self] {
        let request = NSFetchRequest<Self>(entityName: String(describing: self))
        configurationBlock(request)
        return try context.journal.fetch(request)
    }
}
