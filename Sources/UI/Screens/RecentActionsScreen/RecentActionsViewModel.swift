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

    func execute(_ action: ActionEntry) {
        run {
            let url = action.payload
            UIApplication.shared.open(url)
        }
    }

    func openNote(for action: ActionEntry) {
        run { () throws(JournalError) in
            try coordinator.openNote(for: action)
        }
    }

    func delete(_ action: ActionEntry) {
        run { () throws(JournalError) in
            viewContext.delete(action)
            try viewContext.journal.save()
        }
    }
}
