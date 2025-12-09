@MainActor
protocol ActionLinksListViewCoordinator: AnyObject {
    func show(_ actionLink: ActionLink)
    func addActionLink(onFinish: @escaping (ActionLink) -> Void)
    func showActionLinksGallery()
}
