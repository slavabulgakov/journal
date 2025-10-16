import CoreData

enum ListViewSwipeAction<Model: NSManagedObject> {
    case none
    case onlyDelete
    case action(title: String, systemImage: String, action: (Model) -> Void)
}
