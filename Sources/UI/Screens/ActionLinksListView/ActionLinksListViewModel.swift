import SwiftUI
import CoreData

final class ActionLinksListViewModel: BaseViewModel, ListViewModel {
    private let context: NSManagedObjectContext
    private let dataSource: DataSource<ActionLink, ActionLinkModel>
    @Published var items = [ActionLinksListItem]()
    var title: String = "ActionLinksListViewModel"
    private let coordinator: ActionLinksListViewCoordinator

    init(_ context: NSManagedObjectContext, coordinator: ActionLinksListViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        dataSource = DataSource(context, fetchRequest: ActionLink.makeDefaultFetchRequest()) { entity in
            ActionLinkModel(id: entity.id, title: entity.name)
        }
        super.init()
        dataSource.mapPublishedItems({ model in
            ActionLinksListItem(
                id: model.id,
                title: model.title,
                tap: { [weak self] in self?.coordinator.show(model) },
                delete: { [weak self] in self?.delete(actionLink: model) }
            )
        }).assign(to: &$items)
    }

    @MainActor
    func add() {
        coordinator.add { [weak coordinator] entity in
            coordinator?.show(entity)
        }
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }

    private func delete(actionLink: ActionLinkModel) {
        run {
            try context.performAndWait {
                let fetchRequest = ActionLink.makeDefaultFetchRequest(format: "%K == %@", args: #keyPath(ActionLink.id), actionLink.id as CVarArg)
                context.entities(fetchRequest).forEach(context.delete)
                if context.hasChanges {
                    try context.save()
                    fetch()
                }
            }
        }
    }
}
