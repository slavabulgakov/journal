final class TransformConfigHolder {
    var transformConfig = [String: CustomFieldDefinition.VariableTransforms]()
    var onTransformConfigChange: (([String: CustomFieldDefinition.VariableTransforms]) -> Void)?
}
