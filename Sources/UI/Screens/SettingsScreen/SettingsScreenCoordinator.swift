@MainActor
protocol SettingsScreenCoordinator {
    func showCustomFieldDefinitions()
    func showCallerIDSettings()
    func showImportContentView(_ externalContent: any ExternalContent)
}
