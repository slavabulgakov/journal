@MainActor
protocol DebugPanelViewCoordinator {
    func showDebugDuplicationView()
    func dismiss()
}

final class DebugPanelViewCoordinatorImplementation: BaseCoordinator, DebugPanelViewCoordinator {
    func showDebugDuplicationView() {
        presenter.show(screenFactory.makeDebugDuplicationView())
    }

    func dismiss() {
        presenter.dismiss()
    }
}

final class DebugPanelViewCoordinatorMock: DebugPanelViewCoordinator {
    func showDebugDuplicationView() {}
    func dismiss() {}
}
