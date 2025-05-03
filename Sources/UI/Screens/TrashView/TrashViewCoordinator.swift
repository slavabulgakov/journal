@MainActor
protocol TrashViewCoordinator {
    func show(_ note: Note)
}

extension RootCoordinator: TrashViewCoordinator {}
