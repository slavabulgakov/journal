import CoreData

@MainActor
protocol NewListViewModel: ObservableObject {
    associatedtype Model: NSManagedObject
    var fetchLimit: Int { get set }
    var hasFetchLimitReached: Bool { get set }
    var fetchRequest: NSFetchRequest<Model> { get }
    var shouldShowLoadingCell: Bool { get }
    var context: NSManagedObjectContext { get }
    var title: String { get }
    var header: NewListViewHeader? { get }
    func loadAll()
    func tap(_ folder: Model)
    func delete(_ folder: Model)
    func updateItemsCount(_ count: Int)
    func add()
}

extension NewListViewModel {
    var shouldShowLoadingCell: Bool {
        fetchLimit > 0 && hasFetchLimitReached
    }

    func loadAll() {
        fetchLimit = 0
    }

    func updateItemsCount(_ count: Int) {
        if fetchLimit > 0 {
            hasFetchLimitReached = count >= fetchLimit
        }
    }
}

struct NewListViewHeader {
    let title: String
    let onTap: () -> Void
}
