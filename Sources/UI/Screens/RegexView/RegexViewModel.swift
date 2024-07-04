import Foundation

final class RegexViewModel: ObservableObject {
    @Published var regex: String
    private let coordinator: RegexViewCoordinator

    init(regex: String, coordinator: RegexViewCoordinator) {
        self.regex = regex
        self.coordinator = coordinator
    }

    @MainActor 
    func done() {
        coordinator.dismissAndReturn(regex: regex)
    }

    @MainActor 
    func cancel() {
        coordinator.dismiss()
    }
}
