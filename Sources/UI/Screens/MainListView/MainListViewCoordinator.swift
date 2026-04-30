@MainActor
protocol MainListViewCoordinator {
    func showFoldersList()
    func showCustomFieldDefinitions()
    func showImportContentView(_ externalContent: ExternalContent)
}
