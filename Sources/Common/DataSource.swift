import SwiftUI
import CoreData
import Combine

final class DataSource<Entity: NSManagedObject, T>: NSObject, ObservableObject, NSFetchedResultsControllerDelegate {
    @Published var items = [T]()
    private let fetchedResultsController: NSFetchedResultsController<Entity>
    private let makeModel: (Entity) -> T

    init(_ context: NSManagedObjectContext, fetchRequest: NSFetchRequest<Entity>, makeModel: @escaping (Entity) -> T) {
        fetchedResultsController = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        self.makeModel = makeModel
        super.init()
        fetchedResultsController.delegate = self
    }

    func fetch() throws {
        try fetchedResultsController.performFetch()
        items = (fetchedResultsController.fetchedObjects ?? []).map(makeModel)
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        guard let entities = controller.fetchedObjects as? [Entity] else { return }
        items = entities.map(makeModel)
    }

    func mapPublishedItems<Output>(_ map: @escaping (T) -> Output) -> Publishers.Map<Published<[T]>.Publisher, [Output]> {
        $items.map({ entities in entities.map(map) })
    }
}
