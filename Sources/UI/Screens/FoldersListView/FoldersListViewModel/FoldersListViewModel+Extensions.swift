extension FoldersListViewModel {
    var swipeAction: ListViewSwipeAction<Folder> {
        .action(title: "Edit", systemImage: "pencil", action: { folder in
            self.coordinator.showFolder(folder, onFinish: { _ in })
        })
    }

    func add() {
        coordinator.showFolder(nil) { [coordinator] folder in
            coordinator.showNotes(for: folder)
        }
    }
}
