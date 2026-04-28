@MainActor
protocol ActionLinksListViewCoordinator: AnyObject {
    func show(_ customFieldDefinition: CustomFieldDefinition)
    func addActionLink(onFinish: @escaping (CustomFieldDefinition) -> Void)
    func showActionLinksGallery()
}
