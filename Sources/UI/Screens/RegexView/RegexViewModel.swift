import Foundation

final class RegexViewModel: ObservableObject {
    @Published var regex: String {
        didSet {
            findMatches()
        }
    }
    @Published var example: String = "" {
        didSet {
            findMatches()
        }
    }
    @Published var isAlertShown = false
    var isDoneDisabled: Bool { trimmedRegex.isEmpty }
    var exampleMatches: String = ""
    var alertMessage: String {
        "The regex `\(trimmedRegex)` already exists."
    }
    private let coordinator: RegexViewCoordinator
    private let originalRegex: String?
    private let regexes: [String]
    private var trimmedRegex: String { regex.trimmingCharacters(in: .whitespacesAndNewlines) }

    init(regex: String?, regexes: [String], coordinator: RegexViewCoordinator) {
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
        guard !regexes.contains(where: { $0 == trimmedRegex }) else {
            isAlertShown = true
            return
        }
        regexes.append(trimmedRegex)
        coordinator.dismissAndReturn(regexes)
    }

    @MainActor
    func cancel() {
        coordinator.dismiss()
    }

    private func findMatches() {
        do throws(JournalError) {
            let matches = try example.matches(for: regex.variables, using: regex)
            let data = try JournalError.wrap(JSONSerialization.data(withJSONObject: matches, options: [.prettyPrinted]))
            exampleMatches = try String(data: data, encoding: .utf8).unwrap()
        } catch {
            var message = "Error: \(error.localizedDescription)"
            switch error {
            case .unexpected(_, _, _, _, _, let originalError?):
                message = message + " \(originalError)"
            case .unexpected(_, _, _, _, _, nil), .expected:
                break
            }
            exampleMatches = message
        }
    }
}
