import SwiftUI
import CoreData

final class ActionLinksListViewModel: BaseViewModel {
    let viewContext: NSManagedObjectContext
    let headers: [ListViewHeader] = []
    let swipeAction: ListViewSwipeAction<ActionLink> = .onlyDelete
    var deletingActionLink: ActionLink?
    @Published var isActionLinkDeleting = false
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

    func delete() {
        run { () throws(JournalError) in
            let actionLink = try deletingActionLink.unwrap()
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

    func onDelete(_ actionLink: ActionLink) {
        deletingActionLink = actionLink
        isActionLinkDeleting = true
    }
}
