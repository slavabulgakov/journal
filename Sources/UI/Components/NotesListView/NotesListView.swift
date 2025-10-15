import SwiftUI

struct NotesListView: View {
    @StateObject var viewModel: NotesListViewModel

    init(
        content: NotesListViewModel.Content,
        swipeAction: ListViewSwipeAction<Note>,
        onTap: @escaping (Note) -> Void,
        entityListenersManager: EntityListenersManager,
        contextProvider: ContextProvider
    ) {
        let vm = NotesListViewModel(
            content: content,
            swipeAction: swipeAction,
            onTap: onTap,
            entityListenersManager: entityListenersManager,
            contextProvider: contextProvider
        )
        _viewModel = StateObject(wrappedValue: vm)
    }

    var body: some View {
        ListView<NotesListViewModel, NoteListItemView>(viewModel: viewModel)
    }
}
