@MainActor
protocol FoldersListScreenCoordinator {
    func showNotes(for folder: Folder)
    func showAllNotes()
    func showNotesFolder()
    func showSettings(for folder: EntityID<Folder>?, onFinish: @escaping (Folder) -> Void)
    func show(_ note: Note)
    func showTrash()
    func showPremiumLimitWarning(
        maxFoldersCount: Int,
        currentFoldersCount: Int,
        onFinish: @escaping (Bool) -> Void
    )
}
