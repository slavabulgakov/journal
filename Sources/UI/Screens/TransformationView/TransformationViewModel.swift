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
    private let coordinator: TransformationViewCoordinator

    init(
        _ transformation: ActionLink.Transformation?,
        transformations: [ActionLink.Transformation], 
        coordinator: TransformationViewCoordinator
    ) {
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
            transformations.removeAll { $0.regex == transformation.regex }
        }
        let transformation = ActionLink.Transformation(regex: regex, pattern: pattern)
        guard force || !transformations.contains(transformation) else {
            isAlertShown = true
            return
        }
        transformations.append(transformation)
        coordinator.dismissAndReturn(transformations)
    }

    @MainActor
    func cancel() {
        coordinator.dismiss()
    }
}
