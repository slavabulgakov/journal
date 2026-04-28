import Foundation

final class TransformViewModel: ObservableObject {
    @Published var regex: String {
        didSet {
            transformExample()
        }
    }
    @Published var pattern: String {
        didSet {
            transformExample()
        }
    }
    @Published var example: String = "" {
        didSet {
            transformExample()
        }
    }
    var transformedExample: String = ""
    @Published var isAlertShown = false
    var alertMessage: String {
        "The transform with regex `\(regex)` and pattern `\(pattern) is already exist."
    }
    private let transform: CustomFieldDefinition.Transform?
    private let transforms: [CustomFieldDefinition.Transform]
    private let coordinator: TransformViewCoordinator

    init(
        _ transform: CustomFieldDefinition.Transform?,
        transforms: [CustomFieldDefinition.Transform],
        coordinator: TransformViewCoordinator
    ) {
        self.regex = transform?.regex ?? ""
        self.pattern = transform?.pattern ?? ""
        self.transform = transform
        self.transforms = transforms
        self.coordinator = coordinator
    }

    @MainActor
    func done() {
        var transforms = transforms
        var index = transforms.count
        if let transform, let i = transforms.firstIndex(of: transform) {
            index = i
            transforms.removeAll(where: { $0 == transform })
        }
        let transform = CustomFieldDefinition.Transform(regex: regex, pattern: pattern)
        if transforms.contains(transform) {
            isAlertShown = true
            return
        }
        transforms.insert(transform, at: index)
        coordinator.dismissAndReturn(transforms)
    }

    @MainActor
    func cancel() {
        coordinator.dismiss()
    }

    private func transformExample() {
        do throws(JournalError) {
            transformedExample = try example.transform(regex: regex, pattern: pattern) ?? ""
        } catch {
            var message = "Error: \(error.localizedDescription)"
            switch error {
            case .unexpected(_, _, _, _, _, let originalError?):
                message = message + " \(originalError)"
            case .unexpected(_, _, _, _, _, nil), .expected:
                break
            }
            transformedExample = message
        }
    }
}
