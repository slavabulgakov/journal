@MainActor
protocol DebugPanelViewCoordinator {
    func showDebugDuplicationView()
    func dismiss()
}

final class DebugPanelViewCoordinatorImplementation: BaseModalCoordinator<Void>, DebugPanelViewCoordinator {
    func showDebugDuplicationView() {
        presenter.show(screenFactory.makeDebugDuplicationView())
    }
}

final class DebugPanelViewCoordinatorMock: DebugPanelViewCoordinator {
    func showDebugDuplicationView() {}
    func dismiss() {}
}
