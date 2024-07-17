final class TransformationsViewCoordinator: BaseCoordinator {
    func showTransformationView(
        transformation: ActionLink.Transformation?,
        transformations: [ActionLink.Transformation],
        onFinish: @escaping ([ActionLink.Transformation]) -> Void
    ) {
        presenter.present(screenFactory.makeTransformationView(transformation: transformation, transformations: transformations, onFinish: onFinish))
    }
}
