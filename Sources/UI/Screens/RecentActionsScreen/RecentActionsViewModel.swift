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
        analytics.track(JournalAnalyticsEvent.screenOpened(.recentActions))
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
                analytics.track(JournalAnalyticsEvent.recentActionExecuted)
            }
        }
    }

    func openNote(for action: RecentAction) {
        run { () throws(JournalError) in
            try coordinator.openNote(for: action)
            analytics.track(JournalAnalyticsEvent.recentActionNoteOpened)
        }
    }

    func delete(_ actions: [RecentAction]) {
        run { () throws(JournalError) in
            actions.forEach(viewContext.delete)
            try viewContext.journal.saveOrRollback()
            analytics.track(JournalAnalyticsEvent.recentActionsDeleted(count: actions.count))
        }
    }
}
