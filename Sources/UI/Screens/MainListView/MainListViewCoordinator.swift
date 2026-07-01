@MainActor
protocol MainListViewCoordinator {
    func showCustomFieldDefinitions()
    func showCallerIDSettings()
    func showImportContentView(_ externalContent: ExternalContent)
}
