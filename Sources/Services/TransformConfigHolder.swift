final class TransformConfigHolder {
    var transformConfig = [String: ActionLink.VariableTransforms]()
    var onTransformConfigChange: (([String: ActionLink.VariableTransforms]) -> Void)?
}
