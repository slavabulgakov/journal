import CoreData

final class Attachment: NSManagedObject, Managed, Duplicatable {
    static var defaultSortDescriptors: [NSSortDescriptor] { [] }
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var fileName: String
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var permanentlyDeleted: Date?
    @NSManaged fileprivate(set) var isSystemPrefilled: Bool

    static func insert(context: NSManagedObjectContext, data: Data, fileName: String) -> Attachment {
        let object = Attachment(context: context)
        object.id = UUID()
        object.created = .now
        object.data = data
        object.fileName = fileName
        return object
    }
    
    func reconnectRelationships(to winner: Attachment) {
    }
    
    func updateCreated(_ date: Date) {
        created = date
    }
    
    func markAsDeduplicated() {
        deduplicated = .now
    }

    func markAsPermanentlyDeleted() {
        permanentlyDeleted = .now
    }

    func markAsSystemPrefilled() {
        isSystemPrefilled = true
    }
}
