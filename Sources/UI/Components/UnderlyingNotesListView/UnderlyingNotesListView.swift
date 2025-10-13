import SwiftUI

struct UnderlyingNotesListView: View {
    @StateObject var viewModel: UnderlyingNotesListViewModel

    init(
        content: UnderlyingNotesListViewModel.Content,
        swipeAction: ListViewSwipeAction<Note>,
        onTap: @escaping (Note) -> Void,
        entityListenersManager: EntityListenersManager,
        contextProvider: ContextProvider
    ) {
        let vm = UnderlyingNotesListViewModel(
            content: content,
            swipeAction: swipeAction,
            onTap: onTap,
            entityListenersManager: entityListenersManager,
            contextProvider: contextProvider
        )
        _viewModel = StateObject(wrappedValue: vm)
    }

    var body: some View {
        ListView<UnderlyingNotesListViewModel, NoteListItemView>(viewModel: viewModel)
    }
}
