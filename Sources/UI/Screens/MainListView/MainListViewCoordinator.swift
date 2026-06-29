@MainActor
protocol MainListViewCoordinator {
    func showFoldersList()
    func showCustomFieldDefinitions()
    func showRecentActions()
    func showCallerIDSettings()
    func showImportContentView(_ externalContent: ExternalContent)
}
