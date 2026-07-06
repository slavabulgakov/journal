@MainActor
protocol SettingsTabCoordinatorDelegate: AnyObject {
    func addCustomFieldDefinition(onFinish: @escaping (CustomFieldDefinition) -> Void)
    func showImportContentView(_ externalContent: any ExternalContent)
}
