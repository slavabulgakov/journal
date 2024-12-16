import SwiftUI
import CoreData

final class ActionLinksListViewModel: BaseViewModel, ListViewModel {
    let context: NSManagedObjectContext
    let title: String = "ActionLinksListViewModel"
    let header: ListViewHeader? = nil
    let systemImage: String? = nil
    let swipeAction: ListViewSwipeAction<ActionLink>? = nil
    private let coordinator: ActionLinksListViewCoordinator

    init(_ context: NSManagedObjectContext, coordinator: ActionLinksListViewCoordinator) {
        self.context = context
        self.coordinator = coordinator
        super.init()
    }

    func add() {
        coordinator.add { [weak coordinator] entity in
            coordinator?.show(entity)
        }
    }

    func delete(_ actionLink: ActionLink) {
        run {
            context.delete(actionLink)
            if context.hasChanges {
                try context.save()
            }
        }
    }

    func tap(_ actionLink: ActionLink) {
        coordinator.show(actionLink)
    }

    func makeFetchRequest() -> NSFetchRequest<ActionLink> {
        ActionLink.makeDefaultFetchRequest()
    }
}
