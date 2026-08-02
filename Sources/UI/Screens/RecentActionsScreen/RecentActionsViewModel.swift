import CoreData
import UIKit

final class RecentActionsViewModel: BaseViewModel {
    private let coordinator: RecentActionsScreenCoordinator
    private let contextProvider: ContextProvider
    var viewContext: NSManagedObjectContext { contextProvider.viewContext }

    init(coordinator: RecentActionsScreenCoordinator, contextProvider: ContextProvider) {
        self.coordinator = coordinator
        self.contextProvider = contextProvider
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
            }
        }
    }

    func openNote(for action: RecentAction) {
        run { () throws(JournalError) in
            try coordinator.openNote(for: action)
        }
    }

    func delete(_ actions: [RecentAction]) {
        run { () throws(JournalError) in
            actions.forEach(viewContext.delete)
            try viewContext.journal.saveOrRollback()
        }
    }
}
