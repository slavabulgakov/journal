import CoreData

@MainActor
protocol NewListViewModel: ObservableObject {
    associatedtype Model: NSManagedObject
    var context: NSManagedObjectContext { get }
    var title: String { get }
    var header: NewListViewHeader? { get }
    func tap(_ folder: Model)
    func delete(_ folder: Model)
    func add()
    func makeFetchRequest() -> NSFetchRequest<Model>
}

struct NewListViewHeader {
    let title: String
    let onTap: () -> Void
}
