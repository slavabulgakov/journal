import SwiftUI
import CoreData

final class CustomFieldDefinitionsListViewModel: BaseViewModel {
    let viewContext: NSManagedObjectContext
    let headers: [ListViewHeader] = []
    let swipeAction: ListViewSwipeAction<CustomFieldDefinition> = .onlyDelete
    private let coordinator: CustomFieldDefinitionsListViewCoordinator

    init(coordinator: CustomFieldDefinitionsListViewCoordinator, contextProvider: ContextProvider) {
        viewContext = contextProvider.viewContext
        self.coordinator = coordinator
        super.init()
    }

    func add() {
        coordinator.addCustomFieldDefinition { [weak coordinator] entity in
            coordinator?.show(entity)
        }
    }

    func delete(_ customFieldDefinition: CustomFieldDefinition) {
        run { () throws(JournalError) in
            viewContext.delete(customFieldDefinition)
            try viewContext.journal.save()
        }
    }

    func tap(_ customFieldDefinition: CustomFieldDefinition) {
        coordinator.show(customFieldDefinition)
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
        coordinator.showCustomFieldDefinitionsGallery()
    }
}
