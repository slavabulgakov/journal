@MainActor
protocol ActionLinksListViewCoordinator: AnyObject {
    func show(_ customFieldDefinition: CustomFieldDefinition)
    func addCustomFieldDefinition(onFinish: @escaping (CustomFieldDefinition) -> Void)
    func showActionLinksGallery()
}
