import Foundation

final class TransformConfigViewModel: ObservableObject {
    @Published var transformConfig: [String: ActionLink.VariableTransforms] {
        didSet {
            holder.onTransformConfigChange?(transformConfig)
        }
    }
    var transformConfigArray: [ActionLink.VariableTransforms] {
        transformConfig.values.sorted { $0.variable.compare($1.variable) == .orderedAscending }
    }
    private let coordinator: TransformConfigViewCoordinator
    private let holder: TransformConfigHolder

    init(
        coordinator: TransformConfigViewCoordinator,
        holder: TransformConfigHolder
    ) {
        self.coordinator = coordinator
        self.transformConfig = holder.transformConfig
        self.holder = holder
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
