import SwiftUI
import CoreData

struct FoldersListView: View {
    @State private var error: Error? = nil
    var swipeAction: ListViewSwipeAction<Folder>
    var headers: [ListViewHeader]
    var onTap: (Folder) -> Void
    var contextProvider: ContextProvider

    var body: some View {
        ListView<FolderListItemView>(
            makeFetchRequest: makeFetchRequest,
            headers: headers,
            swipeAction: swipeAction,
            onTap: onTap,
            onDelete: delete,
            viewContext: contextProvider.viewContext
        )
        .errorAlert(error: $error)
    }

    private func makeFetchRequest() -> NSFetchRequest<Folder> {
        Folder.makeDefaultFetchRequest()
    }

    private func delete(_ folder: Folder) {
        let viewContext = contextProvider.viewContext
        viewContext.delete(folder)
        do throws(JournalError) {
            try viewContext.journal.saveIfNeeded()
        } catch {
            viewContext.rollback()
            self.error = error
        }
    }
}

extension FoldersListView {
    init(
        swipeAction: ListViewSwipeAction<Folder>,
        onTap: @escaping (Folder) -> Void,
        onTapAllNotes: @escaping () -> Void,
        onTapNotes: @escaping () -> Void,
        contextProvider: ContextProvider
    ) {
        let headers: [ListViewHeader] = [
            .makeFolderHeader(title: "All notes") {
                onTapAllNotes()
            },
            .makeFolderHeader(title: "Notes") {
                onTapNotes()
            },
        ]
        self.init(swipeAction: swipeAction, headers: headers, onTap: onTap, contextProvider: contextProvider)
    }
}
