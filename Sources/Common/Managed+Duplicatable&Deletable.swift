import CoreData

extension Managed where Self: Duplicatable & Deletable {
    static var defaultPredicate: NSPredicate? {
        .init(format: "\(Constants.deduplicatedFieldName) == nil AND \(Constants.deletedByUserFieldName) == nil")
    }
}
