import SwiftUI
import CoreData

struct FoldersListView: View {
    var swipeAction: ListViewSwipeAction<Folder>
    var headers: [ListViewSupplementaryItem]
    var footers: [ListViewSupplementaryItem]
    var onTap: (Folder) -> Void
    var onDelete: (Folder) -> Void = { _ in }
    var contextProvider: ContextProvider

    var body: some View {
        ListView<FolderListItemView>(
            makeFetchRequest: Self.makeFetchRequest,
            headers: headers,
            footers: footers,
            swipeAction: swipeAction,
            onTap: onTap,
            onDelete: onDelete,
            viewContext: contextProvider.viewContext
        )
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
}

extension FoldersListView {
    init(
        swipeAction: ListViewSwipeAction<Folder>,
        footers: [ListViewSupplementaryItem] = [],
        onTap: @escaping (Folder) -> Void,
        onDelete: @escaping (Folder) -> Void = { _ in },
        onTapAllNotes: @escaping () -> Void,
        onTapNotes: @escaping () -> Void,
        contextProvider: ContextProvider
    ) {
        let headers: [ListViewSupplementaryItem] = [
            .makeFolderHeader(id: "allNotes", title: String(localized: .allNotes)) {
                onTapAllNotes()
            },
            .makeFolderHeader(id: "notes", title: String(localized: .notes)) {
                onTapNotes()
            },
        ]
        self.init(
            swipeAction: swipeAction,
            headers: headers,
            footers: footers,
            onTap: onTap,
            onDelete: onDelete,
            contextProvider: contextProvider
        )
    }
}
