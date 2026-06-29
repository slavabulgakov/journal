import CoreData
import UIKit

final class RecentActionsViewModel: BaseViewModel {
    private let coordinator: RecentActionsScreenCoordinator
    private let contextProvider: ContextProvider
    var viewContext: NSManagedObjectContext { contextProvider.viewContext }
    static let maxRecentActionsCount = 100

    init(coordinator: RecentActionsScreenCoordinator, contextProvider: ContextProvider) {
        self.coordinator = coordinator
        self.contextProvider = contextProvider
        super.init()
    }

    func execute(_ action: ActionEntry) {
        let url = action.payload
        UIApplication.shared.open(url)
        ActionEntry.saveRecentAction(
            into: viewContext,
            title: action.title,
            payload: action.payload,
            note: action.note,
            noteTitle: action.noteTitle
        )
    }

    func openNote(for action: ActionEntry) {
        run { () throws(JournalError) in
            try coordinator.openNote(for: action)
        }
    }

    func delete(_ actions: [ActionEntry]) {
        run { () throws(JournalError) in
            actions.forEach(viewContext.delete)
            try viewContext.journal.saveOrRollback()
        }
    }
}
