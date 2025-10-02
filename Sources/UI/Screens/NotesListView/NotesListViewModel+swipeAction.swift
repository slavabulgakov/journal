import Foundation

extension NotesListViewModel {
    var swipeAction: ListViewSwipeAction<Note> {
        .action(title: "move", systemImage: "folder") { [weak self] note in
            self?.move(note)
        }
    }
}
