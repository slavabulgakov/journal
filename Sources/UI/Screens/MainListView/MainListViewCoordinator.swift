@MainActor
protocol MainListViewCoordinator {
    func showFoldersList()
    func showCustomFieldDefinitions()
    func showTrash()
    func showImportContentView(_ externalContent: ExternalContent)
}
