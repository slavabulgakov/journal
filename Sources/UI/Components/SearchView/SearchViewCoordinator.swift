@MainActor
protocol SearchViewCoordinator {
    func show(_ note: Note)
}

extension RootCoordinator: SearchViewCoordinator {}
