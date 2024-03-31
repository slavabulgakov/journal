import CoreData

extension Managed where Self: Duplicatable {
    static func makeSortedUndeletedFetchRequest(format: String = "", args: CVarArg...) -> NSFetchRequest<Self> {
        let request = sortedFetchRequest
        var predicate = NSPredicate(format: "\(Constants.deduplicatedFieldName) == nil")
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
