@MainActor
protocol MainListViewCoordinator {
    func showCustomFieldDefinitions()
    func showRecentActions()
    func showCallerIDSettings()
    func showImportContentView(_ externalContent: ExternalContent)
}
