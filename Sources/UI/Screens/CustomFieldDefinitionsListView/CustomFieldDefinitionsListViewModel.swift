import SwiftUI
import CoreData

final class CustomFieldDefinitionsListViewModel: BaseViewModel {
    let viewContext: NSManagedObjectContext
    let swipeAction: ListViewSwipeAction<CustomFieldDefinition> = .onlyDelete
    private let coordinator: CustomFieldDefinitionsListViewCoordinator
    private let analytics: AnalyticsManagerProtocol

    init(coordinator: CustomFieldDefinitionsListViewCoordinator, contextProvider: ContextProvider, analytics: AnalyticsManagerProtocol) {
        viewContext = contextProvider.viewContext
        self.coordinator = coordinator
        self.analytics = analytics
        super.init()
        analytics.track(JournalAnalyticsEvent.screenOpened(.customFieldDefinitionsList))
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
            analytics.track(JournalAnalyticsEvent.customFieldDefinitionDeleted)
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
