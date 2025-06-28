@MainActor
protocol TransformConfigViewCoordinator {
    func showTransformView(
        transform: ActionLink.Transform?,
        transforms: [ActionLink.Transform],
        onFinish: @escaping ([ActionLink.Transform]) -> Void
    )
}
