import SwiftUI
import CoreData
import Combine

final class ActionLinksListViewModel: BaseViewModel, ListViewModel {
    private let context: NSManagedObjectContext
    private let dataSource: DataSource<ActionLink>
    @Published var items = [ActionLinksListItem]()
    var title: String = "ActionLinksListViewModel"
    private let coordinator: ActionLinksListViewCoordinator
    private var cancellables = [AnyCancellable]()

    init(context: NSManagedObjectContext, coordinator: ActionLinksListViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        dataSource = DataSource(context, fetchRequest: ActionLink.makeDefaultFetchRequest())
        super.init()
        dataSource.mapPublishedItems({ entity in
            ActionLinksListItem(
                id: entity.id,
                title: entity.name,
                tap: { [weak self] in self?.coordinator.show(entity) },
                delete: { [weak self] in self?.delete(actionLink: entity) }
            )
        }).assign(to: &$items)
    }

    @MainActor
    func add() {
        coordinator.add().sink(receiveValue: { [weak coordinator] entity in
            coordinator?.show(entity)
        }).store(in: &cancellables)
    }

    func fetch() {
        run {
            try dataSource.fetch()
        }
    }

    private func delete(actionLink: ActionLink) {
        run {
            context.delete(actionLink)
            if context.hasChanges {
                try context.save()
                fetch()
            }
        }
    }
}
