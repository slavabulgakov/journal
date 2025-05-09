@MainActor
protocol ActionLinksListViewCoordinator: AnyObject {
    func show(_ actionLink: ActionLink)
    func add(onFinish: @escaping (ActionLink) -> Void)
}
