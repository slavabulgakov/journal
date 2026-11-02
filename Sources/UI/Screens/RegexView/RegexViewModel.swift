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
    private static let testSectionFooterDefault = String(localized: "Enter some text to test the regex against.")
    var testSectionFooter: String = testSectionFooterDefault
    var alertMessage: LocalizedStringResource {
        "The regex \"\(trimmedRegex)\" already exists."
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
        guard !example.isEmpty else {
            testSectionFooter = Self.testSectionFooterDefault
            return
        }
        do throws(JournalError) {
            let matches = try example.matches(for: regex.variables, using: regex)
            if matches.isEmpty {
                testSectionFooter = String(localized: "No matches.")
            } else {
                let data = try JournalError.wrap(JSONSerialization.data(withJSONObject: matches, options: [.prettyPrinted, .sortedKeys]))
                let result = try String(data: data, encoding: .utf8).unwrap()
                testSectionFooter = String(localized: "Found:\n\(result)")
            }
        } catch {
            var message = String(localized: "Error:\n\(error.localizedDescription)")
            switch error {
            case .unexpected(_, _, _, _, _, let originalError?):
                message = message + " \(originalError)"
            case .unexpected(_, _, _, _, _, nil), .expected:
                break
            }
            testSectionFooter = message
        }
    }
}
