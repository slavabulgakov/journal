final class DataExtractorViewCoordinator: BaseCoordinator {
    private let onFill: ([String: String]) -> Void

    init(_ presenter: Presenter, screenFactory: ScreenFactory, onFill: @escaping ([String: String]) -> Void) {
        self.onFill = onFill
        super.init(presenter, screenFactory: screenFactory)
    }
    
    func dismissAndReturn(_ selection: [String: String]) {
        presenter.dismiss(completion: { [weak self] in
            self?.onFill(selection)
        })
    }

    func dismiss() {
        presenter.dismiss()
    }
}
