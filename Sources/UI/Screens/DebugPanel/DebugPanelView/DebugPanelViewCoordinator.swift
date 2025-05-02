#if DEBUG
@MainActor
protocol DebugPanelViewCoordinator {
    func showDebugDuplicationView()
    func showDebugPerfomanceView()
    func dismiss()
}

final class DebugPanelViewCoordinatorImplementation: OldBaseModalCoordinator<Void>, DebugPanelViewCoordinator {
    func showDebugDuplicationView() {
        presenter.show(screenFactory.makeDebugDuplicationView())
    }

    func showDebugPerfomanceView() {
        presenter.show(screenFactory.makePerfomanceView())
    }
}

final class DebugPanelViewCoordinatorMock: DebugPanelViewCoordinator {
    func showDebugDuplicationView() {}
    func showDebugPerfomanceView() {}
    func dismiss() {}
}
#endif
