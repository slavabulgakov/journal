final class FolderViewCoordinator: BaseModalCoordinator<Folder> {
    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
        presenter.present(screenFactory.makePickNotesView(selectNote: onFinish))
    }
}
