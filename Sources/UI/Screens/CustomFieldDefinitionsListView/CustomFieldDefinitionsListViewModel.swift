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
    }

    func trackSeenEvent() {
        analytics.track(CustomFieldDefinitionTracking.Screen.list)
    }

    func add() {
        analytics.track(CustomFieldDefinitionTracking.Event.add)
        coordinator.addCustomFieldDefinition { [weak coordinator] entity in
            coordinator?.show(entity)
        }
    }

    func delete(_ customFieldDefinition: CustomFieldDefinition) {
        run { () throws(JournalError) in
            customFieldDefinition.delete(in: viewContext)
            try viewContext.journal.save()
            analytics.track(CustomFieldDefinitionTracking.Event.deleted)
        }
    }

    func tap(_ customFieldDefinition: CustomFieldDefinition) {
        analytics.track(CustomFieldDefinitionTracking.Event.openField)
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

    func showImportFildView(_ result: Result<[URL], any Error>) {
        analytics.track(ImportTracking.Event.fromFild)
        switch result {
        case .success(let urls):
            let url = urls.first
            if let url,
               let uti = try? url.secure.resourceValues(forKeys: [.contentTypeKey]).contentType,
               uti.conforms(to: .fild) {
                coordinator.showImportContentView(PrefilledExternalContent([.fild: .fileURL(url)]))
            } else {
                error = JournalError.unexpected()
            }
        case .failure(let failure):
            error = .unexpected(originalError: failure)
        }
    }
}
