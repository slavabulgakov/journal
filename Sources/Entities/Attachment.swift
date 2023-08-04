import CoreData

final class Attachment: NSManagedObject, Managed {
    static let defaultSortDescriptors = [NSSortDescriptor]()
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var fileName: String
    
    static func insert(context: NSManagedObjectContext, data: Data, fileName: String) -> Attachment {
        let object = Attachment(context: context)
        object.id = UUID()
        object.data = data
        object.fileName = fileName
        return object
    }
}
