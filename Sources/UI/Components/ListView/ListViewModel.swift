import CoreData

@MainActor
protocol ListViewModel: ObservableObject {
    associatedtype Model: NSManagedObject
    var context: NSManagedObjectContext { get }
    var title: String { get }
    var header: ListViewHeader? { get }
    var systemImage: String? { get }
    var swipeAction: ListViewSwipeAction<Model>? { get }
    func tap(_ folder: Model)
    func delete(_ folder: Model)
    func add()
    func makeFetchRequest() -> NSFetchRequest<Model>
}

struct ListViewHeader {
    let title: String
    let onTap: () -> Void
}

struct ListViewSwipeAction<Model: NSManagedObject> {
    let title: String
    let systemImage: String
    let action: (Model) -> Void
}
