extension FoldersListViewModel {
    var swipeAction: ListViewSwipeAction<Folder> {
        .action(title: "Edit", systemImage: "pencil", action: { [coordinator] folder in
            coordinator.showFolder(folder, onFinish: { _ in })
        })
    }
}
