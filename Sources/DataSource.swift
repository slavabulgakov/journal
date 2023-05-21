import SwiftUI
import CoreData

final class DataSource<T: NSManagedObject, S>: NSObject, ObservableObject, NSFetchedResultsControllerDelegate {
    @Published var items = [S]()
    private let context: NSManagedObjectContext
    private let fetchedResultsController: NSFetchedResultsController<T>
    private let map: (T) -> S

    init(context: NSManagedObjectContext, fetchRequest: NSFetchRequest<T>, map: @escaping (T) -> S) {
        self.context = context
        self.map = map
        fetchedResultsController = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        super.init()
        fetchedResultsController.delegate = self
    }

    func fetch() throws {
        try fetchedResultsController.performFetch()
        let entities = fetchedResultsController.fetchedObjects ?? []
        items = entities.map(map)
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        guard let entities = controller.fetchedObjects as? [T] else { return }
        items = entities.map(map)
    }
}
