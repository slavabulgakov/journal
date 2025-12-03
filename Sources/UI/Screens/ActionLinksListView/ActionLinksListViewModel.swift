import SwiftUI
import CoreData

final class ActionLinksListViewModel: BaseViewModel {
    let viewContext: NSManagedObjectContext
    let headers: [ListViewHeader] = []
    let swipeAction: ListViewSwipeAction<ActionLink> = .onlyDelete
    private let coordinator: ActionLinksListViewCoordinator

    init(coordinator: ActionLinksListViewCoordinator, contextProvider: ContextProvider) {
        viewContext = contextProvider.viewContext
        self.coordinator = coordinator
        super.init()
    }

    func add() {
        coordinator.addActionLink { [weak coordinator] entity in
            coordinator?.show(entity)
        }
    }

    func delete(_ actionLink: ActionLink) {
        run { () throws(JournalError) in
            viewContext.delete(actionLink)
            try viewContext.journal.save()
        }
    }

    func tap(_ actionLink: ActionLink) {
        coordinator.show(actionLink)
    }

    func makeFetchRequest() -> NSFetchRequest<ActionLink> {
        ActionLink.makeDefaultFetchRequest()
    }

    func showGallery() {
        coordinator.showActionLinksGallery()
    }
}
