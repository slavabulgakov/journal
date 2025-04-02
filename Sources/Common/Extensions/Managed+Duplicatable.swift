import CoreData

extension Managed where Self: Duplicatable {
    static var defaultPredicate: NSPredicate? {
        .init(format: "\(Constants.deduplicatedFieldName) == nil")
    }
}
