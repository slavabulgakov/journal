import CoreData
import SwiftUI

@MainActor
final class ScreenBuilder {
    private let contextProvider: ContextProvider
    private let serviceLocator: ServiceLocator
    private var viewContext: NSManagedObjectContext {
        contextProvider.viewContext
    }

    init(contextProvider: ContextProvider, serviceLocator: ServiceLocator) {
        self.contextProvider = contextProvider
        self.serviceLocator = serviceLocator
    }

    @ViewBuilder
    func makeScreen<T: NSManagedObject, V: View>(id: NSManagedObjectID, factory: (T) -> V) -> some View {
        if let entity = viewContext.object(with: id) as? T {
            factory(entity)
        } else {
            UnexpectedScreen(.unexpected(reason: "Entity with id: `\(id)` is not \(T.self)"))
        }
    }

    @ViewBuilder
    func makeScreen<Entity: NSManagedObject, Screen: View, P0, P1, each D>(
        id: NSManagedObjectID,
        map: (Entity) -> P0,
        factory: (P0, P1, repeat each D) -> Screen,
        parameters p1: P1
    ) -> some View {
        if let entity = viewContext.object(with: id) as? Entity {
            let p0 = map(entity)
            serviceLocator.make(factory: factory, parameters: p0, p1)
        } else {
            UnexpectedScreen(.unexpected(reason: "Entity with id: `\(id)` is not \(Entity.self)"))
        }
    }
}
