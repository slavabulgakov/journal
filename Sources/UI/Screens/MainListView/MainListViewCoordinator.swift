@MainActor
protocol MainListViewCoordinator {
    func showFoldersList()
    func showCustomFieldDefinitions()
    func showCallerIDSettings()
    func showImportContentView(_ externalContent: ExternalContent)
}
