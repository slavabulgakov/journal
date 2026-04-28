import SwiftUI
import CoreData

final class ActionLinksListViewModel: BaseViewModel {
    let viewContext: NSManagedObjectContext
    let headers: [ListViewHeader] = []
    let swipeAction: ListViewSwipeAction<CustomFieldDefinition> = .onlyDelete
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

    func delete(_ actionLink: CustomFieldDefinition) {
        run { () throws(JournalError) in
            viewContext.delete(actionLink)
            try viewContext.journal.save()
        }
    }

    func tap(_ actionLink: CustomFieldDefinition) {
        coordinator.show(actionLink)
    }

    nonisolated func makeFetchRequest() -> NSFetchRequest<CustomFieldDefinition> {
        CustomFieldDefinition.makeDefaultFetchRequest()
    }

    func makeFetchRequestFactory() -> (@Sendable (NSManagedObjectContext) -> NSFetchRequest<CustomFieldDefinition>) {
        { [makeFetchRequest] _ in
            makeFetchRequest()
        }
    }

    func showGallery() {
        coordinator.showActionLinksGallery()
    }
}
