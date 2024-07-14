import Foundation

final class TransformationViewModel: ObservableObject {
    @Published var regex: String
    @Published var pattern: String
    @Published var isAlertShown = false
    var alertMessage: String {
        "The transformation with regex `\(regex)` is already exist. Do you want to replace existent transformation?"
    }
    private let transformation: ActionLink.Transformation?
    private let transformations: [ActionLink.Transformation]
    private let coordinator: BaseModalCoordinator<[ActionLink.Transformation]>

    init(_ transformation: ActionLink.Transformation?, transformations: [ActionLink.Transformation], coordinator: BaseModalCoordinator<[ActionLink.Transformation]>) {
        self.regex = transformation?.regex ?? ""
        self.pattern = transformation?.pattern ?? ""
        self.transformation = transformation
        self.transformations = transformations
        self.coordinator = coordinator
    }

    @MainActor
    func done() {
        update(force: false)
    }

    @MainActor
    func replace() {
        update(force: true)
    }

    @MainActor
    private func update(force: Bool) {
        var transformations = transformations
        if let transformation {
            transformations.removeAll(where: { $0.regex == transformation.regex })
        }
        let transformation = ActionLink.Transformation(regex: regex, pattern: pattern)
        guard force || !transformations.contains(where: { $0.regex == transformation.regex }) else {
            isAlertShown = true
            return
        }
        var t = Set(transformations)
        t.update(with: transformation)
        coordinator.dismissAndReturn(Array(t))
    }

    @MainActor
    func cancel() {
        coordinator.dismiss()
    }
}
