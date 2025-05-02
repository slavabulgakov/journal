import Foundation

final class RegexViewModel: ObservableObject {
    @Published var regex: String
    @Published var isAlertShown = false
    var alertMessage: String {
        "The regex `\(regex)` is already exist."
    }
    private let coordinator: OldBaseModalCoordinator<[String]>
    private let originalRegex: String?
    private let regexes: [String]

    init(regex: String?, regexes: [String], coordinator: OldBaseModalCoordinator<[String]>) {
        self.regex = regex ?? ""
        self.regexes = regexes
        self.originalRegex = regex
        self.coordinator = coordinator
    }

    @MainActor 
    func done() {
        var regexes = regexes
        if let originalRegex {
            regexes.removeAll(where: { $0 == originalRegex })
        }
        guard !regexes.contains(where: { $0 == regex }) else {
            isAlertShown = true
            return
        }
        regexes.append(regex)
        coordinator.dismissAndReturn(regexes)
    }

    @MainActor
    func cancel() {
        coordinator.dismiss()
    }
}
