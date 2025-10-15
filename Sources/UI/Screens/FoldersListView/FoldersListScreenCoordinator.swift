@MainActor
protocol FoldersListScreenCoordinator {
    func showNotes(for folder: Folder)
    func showAllNotes()
    func showNotesFolder()
    func showSettings(for folder: Folder?, onFinish: @escaping (Folder) -> Void)
}
