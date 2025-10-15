import CoreData

final class UnderlyingFoldersListViewModel: BaseViewModel, ListViewModel {
    let viewContext: NSManagedObjectContext
    let title: String
    let headers: [ListViewHeader]
    let swipeAction: ListViewSwipeAction<Folder>
    let onTap: (Folder) -> Void

    init(
        swipeAction: ListViewSwipeAction<Folder>,
        onTap: @escaping (Folder) -> Void,
        title: String,
        headers: [ListViewHeader],
        contextProvider: ContextProvider
    ) {
        viewContext = contextProvider.viewContext
        self.swipeAction = swipeAction
        self.onTap = onTap
        self.headers = headers
        self.title = title
        super.init()
    }

    func tap(_ folder: Folder) {
        onTap(folder)
    }

    func delete(_ folder: Folder) {
        run { () throws(JournalError) in
            viewContext.delete(folder)
            try viewContext.journal.saveIfNeeded()
        }
    }

    func makeFetchRequest() -> NSFetchRequest<Folder> {
        Folder.makeDefaultFetchRequest()
    }
}
