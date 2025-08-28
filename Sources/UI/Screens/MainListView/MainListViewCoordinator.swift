@MainActor
protocol MainListViewCoordinator {
    func showFoldersList()
    func showActionLinks()
    func showTrash()
    func showImportContentView(_ externalContent: ExternalContent)
}
