import CoreData
import UIKit

final class RecentActionsViewModel: BaseViewModel {
    private let coordinator: RecentActionsScreenCoordinator
    private let contextProvider: ContextProvider
    private let analytics: AnalyticsManagerProtocol
    var viewContext: NSManagedObjectContext { contextProvider.viewContext }

    init(coordinator: RecentActionsScreenCoordinator, contextProvider: ContextProvider, analytics: AnalyticsManagerProtocol) {
        self.coordinator = coordinator
        self.contextProvider = contextProvider
        self.analytics = analytics
        super.init()
    }

    func execute(_ action: RecentAction) {
        Task {
            await run { () throws(JournalError) in
                let url = action.payload
                try await UIApplication.shared.journal.open(url)
                RecentAction.saveNew(
                    into: viewContext,
                    title: action.title,
                    payload: action.payload,
                    note: action.note,
                    noteTitle: action.noteTitle
                )
                analytics.track(RecentActionsTracking.Event.executed)
            }
        }
    }

    func openNote(for action: RecentAction) {
        run { () throws(JournalError) in
            analytics.track(RecentActionsTracking.Event.openNote)
            try coordinator.openNote(for: action)
        }
    }

    func delete(_ actions: [RecentAction]) {
        run { () throws(JournalError) in
            actions.forEach(viewContext.delete)
            try viewContext.journal.saveOrRollback()
            analytics.track(RecentActionsTracking.Event.delete(count: actions.count))
        }
    }

    func trackSeenEvent() {
        analytics.track(RecentActionsTracking.screen)
    }
}
