import Foundation

final class RegexViewModel: ObservableObject {
    @Published var regex: String
    private let coordinator: BaseModalCoordinator<String>

    init(regex: String, coordinator: BaseModalCoordinator<String>) {
        self.regex = regex
        self.coordinator = coordinator
    }

    @MainActor 
    func done() {
        coordinator.dismissAndReturn(regex)
    }

    @MainActor 
    func cancel() {
        coordinator.dismiss()
    }
}
