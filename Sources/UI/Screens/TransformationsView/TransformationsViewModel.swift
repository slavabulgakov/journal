import Foundation

final class TransformationsViewModel: ObservableObject {
    @Published var variablesTransformations: [ActionLink.VariableTransformations] {
        didSet {
            onVariablesTransformationsChange(variablesTransformations)
        }
    }
    private let coordinator: TransformationsViewCoordinator
    private let onVariablesTransformationsChange: ([ActionLink.VariableTransformations]) -> Void

    init(
        coordinator: TransformationsViewCoordinator,
        variablesTransformations: [ActionLink.VariableTransformations],
        onVariablesTransformationsChange: @escaping ([ActionLink.VariableTransformations]) -> Void
    ) {
        self.coordinator = coordinator
        self.variablesTransformations = variablesTransformations
        self.onVariablesTransformationsChange = onVariablesTransformationsChange
    }

    @MainActor
    func show(_ transformation: ActionLink.Transformation?, variable: String) {
        guard let index = variablesTransformations.firstIndex(where: { $0.variable == variable }) else {
            log(log: "Variable `\(variable)` should exist.", type: .error)
            return
        }
        let transformations = variablesTransformations[index].transformations
        coordinator.showTransformationView(transformation: transformation, transformations: transformations, onFinish: {
            self.variablesTransformations[index].transformations = $0
        })
    }

    func delete(transformation: ActionLink.Transformation, variable: String) {
        guard let index = variablesTransformations.firstIndex(where: { $0.variable == variable }) else {
            log(log: "Variable `\(variable)` should exist.", type: .error)
            return
        }
        variablesTransformations[index].transformations.removeAll(where: { $0.regex == transformation.regex })
    }
}
