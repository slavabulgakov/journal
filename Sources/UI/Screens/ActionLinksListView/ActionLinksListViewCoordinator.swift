@MainActor
protocol ActionLinksListViewCoordinator: AnyObject {
    func show(_ actionLink: CustomFieldDefinition)
    func addActionLink(onFinish: @escaping (CustomFieldDefinition) -> Void)
    func showActionLinksGallery()
}
