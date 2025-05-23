@MainActor
protocol FoldersListViewCoordinator {
    func showNotes(for folder: Folder)
    func showAllNotes()
    func back()
}
