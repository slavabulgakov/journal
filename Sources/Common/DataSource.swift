import SwiftUI
import CoreData
import Combine

final class DataSource<T: NSManagedObject>: NSObject, ObservableObject, NSFetchedResultsControllerDelegate {
    @Published var items = [T]()
    private let fetchedResultsController: NSFetchedResultsController<T>

    init(_ context: NSManagedObjectContext, fetchRequest: NSFetchRequest<T>) {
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
        items = fetchedResultsController.fetchedObjects ?? []
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        guard let entities = controller.fetchedObjects as? [T] else { return }
        items = entities
    }

    func mapPublishedItems<Output>(_ map: @escaping (T) -> Output) -> Publishers.Map<Published<[T]>.Publisher, [Output]> {
        $items.map({ entities in entities.map(map) })
    }
}
