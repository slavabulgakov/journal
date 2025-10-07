import CoreData

@MainActor
protocol ListViewModel: BaseViewModel {
    associatedtype Model: NSManagedObject
    var viewContext: NSManagedObjectContext { get }
    var title: String { get }
    var headers: [ListViewHeader] { get }
    var swipeAction: ListViewSwipeAction<Model> { get }
    func tap(_ model: Model)
    func delete(_ model: Model)
    func makeFetchRequest() -> NSFetchRequest<Model>
}

struct ListViewHeader {
    let title: String
    let systemImage: String
    let onTap: () -> Void

    init(title: String, systemImage: String = "folder", onTap: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.onTap = onTap
    }
}

enum ListViewSwipeAction<Model: NSManagedObject> {
    case none
    case onlyDelete
    case action(title: String, systemImage: String, action: (Model) -> Void)
}
