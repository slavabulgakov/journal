final class SchemeListViewCoordinator: BaseModalCoordinator<Scheme> {
    @MainActor
    func edit(item: Scheme?, onFinish: @escaping () -> Void) {
        presenter.present(screenFactory.makeSchemeView(item, onFinish: onFinish))
    }
}
