@MainActor
protocol MainListViewCoordinator {
    func showFoldersList()
    func showActionLinks()
    func showTrash()
    func showShareContentView(_ externalContent: ExternalContent)
}
