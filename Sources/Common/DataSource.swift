import SwiftUI
import CoreData
import Combine

final class DataSource2<Entity: NSManagedObject, M: Model>: NSObject, ObservableObject, NSFetchedResultsControllerDelegate where Entity == M.Entity {
    @Published var items = [M]()
    private let fetchedResultsController: NSFetchedResultsController<Entity>
    private let makeModel: (Entity) -> M

    init(_ context: NSManagedObjectContext, fetchRequest: NSFetchRequest<Entity>, makeModel: @escaping (Entity) -> M = M.init) {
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

    func mapPublishedItems<Output>(_ map: @escaping (M) -> Output) -> Publishers.Map<Published<[M]>.Publisher, [Output]> {
        $items.map({ entities in entities.map(map) })
    }
}

protocol Model {
    associatedtype Entity: NSManagedObject

    init(entity: Entity)
}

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
