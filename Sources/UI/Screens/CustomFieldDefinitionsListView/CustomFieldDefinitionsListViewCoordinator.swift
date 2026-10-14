@MainActor
protocol CustomFieldDefinitionsListViewCoordinator: AnyObject {
    func show(_ customFieldDefinition: CustomFieldDefinition)
    func addCustomFieldDefinition(onFinish: @escaping (CustomFieldDefinition) -> Void)
    func showCustomFieldDefinitionsGallery()
    func showImportContentView(_ externalContent: any ExternalContent)
}
