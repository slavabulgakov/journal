@MainActor
protocol FoldersListViewCoordinator {
    func showNotes(for folder: Folder)
    func showAllNotes()
    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void)
    func dismiss()
}
