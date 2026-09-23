@MainActor
protocol SettingsScreenCoordinator {
    func showCustomFieldDefinitions()
    func showCallerIDSettings()
    func showHelp()
    func showImportContentView(_ externalContent: any ExternalContent)
}
