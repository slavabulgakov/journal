final class FolderViewCoordinator: BaseCoordinator {
    
    @MainActor
    func back(_ completion: @escaping () -> Void) {
        presenter.dismiss(completion: completion)
    }
}
