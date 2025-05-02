final class TransformationsViewCoordinator: BaseCoordinator {
    func showTransformationView(
        transformation: ActionLink.Transformation?,
        transformations: [ActionLink.Transformation],
        onFinish: @escaping ([ActionLink.Transformation]) -> Void
    ) {
        let nc = presenter.source!.navigationController!
        var coordinator: TransformationViewCoordinator!
        coordinator = TransformationViewCoordinator(screenFactory: screenFactory, navigationController: nc, transformation: transformation, transformations: transformations, onFinish: { transformations in
            if let transformations {
                onFinish(transformations)
            }
        })
        coordinator.start()
    }
}
