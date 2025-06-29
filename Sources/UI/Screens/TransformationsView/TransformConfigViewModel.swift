import Foundation

final class TransformConfigViewModel: ObservableObject {
    @Published var transformConfig: [String: ActionLink.VariableTransforms] {
        didSet {
            onTransformConfigChange(transformConfig)
        }
    }
    var transformConfigArray: [ActionLink.VariableTransforms] {
        transformConfig.values.sorted { $0.variable.compare($1.variable) == .orderedAscending }
    }
    private let coordinator: TransformConfigViewCoordinator
    private let onTransformConfigChange: ([String: ActionLink.VariableTransforms]) -> Void

    init(
        coordinator: TransformConfigViewCoordinator,
        transformConfig: [String: ActionLink.VariableTransforms],
        onTransformConfigChange: @escaping ([String: ActionLink.VariableTransforms]) -> Void
    ) {
        self.coordinator = coordinator
        self.transformConfig = transformConfig
        self.onTransformConfigChange = onTransformConfigChange
    }

    @MainActor
    func show(_ transform: ActionLink.Transform?, variable: String) {
        guard let transforms = transformConfig[variable]?.transforms else {
            log(log: "Variable `\(variable)` should exist.", type: .error)
            return
        }

        coordinator.showTransformView(transform: transform, transforms: transforms) {
            self.transformConfig[variable]?.transforms = $0
        }
    }

    func delete(_ transform: ActionLink.Transform, variable: String) {
        guard var transforms = transformConfig[variable]?.transforms else {
            log(log: "Variable `\(variable)` should exist.", type: .error)
            return
        }
        transforms.removeAll(where: { $0 == transform })
        transformConfig[variable]?.transforms = transforms
    }
}
