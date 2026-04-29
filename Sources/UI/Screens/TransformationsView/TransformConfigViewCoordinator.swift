@MainActor
protocol TransformConfigViewCoordinator {
    func showTransformView(
        transform: CustomFieldDefinition.Transform?,
        transforms: [CustomFieldDefinition.Transform],
        onFinish: @escaping ([CustomFieldDefinition.Transform]) -> Void
    )
}
