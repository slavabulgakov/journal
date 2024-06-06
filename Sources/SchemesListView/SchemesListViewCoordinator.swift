final class SchemeListViewCoordinator: BaseCoordinator {
    @MainActor
    func edit(item: Scheme?, onFinish: @escaping (_ saved: Bool) -> Void) {
        presenter.presentAutoDismissModal(onFinish: onFinish) { back in
            screenFactory.makeSchemeView(item, back: back)
        }
    }
}
