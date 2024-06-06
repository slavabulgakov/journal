final class SchemeListViewCoordinator: BaseCoordinator {
    @MainActor
    func edit(item: Scheme?, onFinish: @escaping (_ saved: Bool) -> Void) {
        presenter.presentModal(screenFactory.makeSchemeView(item, onFinish: onFinish))
    }
}
