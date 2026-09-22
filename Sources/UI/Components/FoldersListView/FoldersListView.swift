import SwiftUI
import CoreData

struct FoldersListView: View {
    @State private var error: Error?
    var swipeAction: ListViewSwipeAction<Folder>
    var headers: [ListViewSupplementaryItem]
    var footers: [ListViewSupplementaryItem]
    var onTap: (Folder) -> Void
    var contextProvider: ContextProvider

    var body: some View {
        ListView<FolderListItemView>(
            makeFetchRequest: Self.makeFetchRequest,
            headers: headers,
            footers: footers,
            swipeAction: swipeAction,
            onTap: onTap,
            onDelete: delete,
            viewContext: contextProvider.viewContext
        )
        .errorAlert(error: $error)
        .foregroundStyle(Color(.label))
    }

    nonisolated static func makeFetchRequest() -> NSFetchRequest<Folder> {
        Folder.makeDefaultFetchRequest()
    }

    static func makeFetchRequestFactory() -> (@Sendable (NSManagedObjectContext) -> NSFetchRequest<Folder>) {
        { _ in 
            Self.makeFetchRequest()
        }
    }

    private func delete(_ folder: Folder) {
        let viewContext = contextProvider.viewContext
        for note in folder.notes {
            note.markAsDeletedByUser()
            note.changeFolder(to: nil)
        }
        folder.delete(in: viewContext)
        do throws(JournalError) {
            try viewContext.journal.saveOrRollback()
        } catch {
            self.error = error
        }
    }
}

extension FoldersListView {
    init(
        swipeAction: ListViewSwipeAction<Folder>,
        footers: [ListViewSupplementaryItem] = [],
        onTap: @escaping (Folder) -> Void,
        onTapAllNotes: @escaping () -> Void,
        onTapNotes: @escaping () -> Void,
        contextProvider: ContextProvider
    ) {
        let headers: [ListViewSupplementaryItem] = [
            .makeFolderHeader(id: "allNotes", title: "All notes") {
                onTapAllNotes()
            },
            .makeFolderHeader(id: "notes", title: "Notes") {
                onTapNotes()
            },
        ]
        self.init(swipeAction: swipeAction, headers: headers, footers: footers, onTap: onTap, contextProvider: contextProvider)
    }
}
