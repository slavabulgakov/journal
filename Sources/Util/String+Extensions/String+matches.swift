import Foundation

extension String {
    func transform(regex: String, pattern: String) throws(JournalError) -> String? {
        let variables = regex.namedCapturingGroup
        let matches = try matches(for: variables, using: regex)
        for match in matches {
            if variables.count == match.count {
                return pattern.replaceVariablesByValues(match)
            }
        }
        return nil
    }

    func matches(for variables: Set<String>, using regex: String) throws(JournalError) -> [[String: String]] {
        try newMatches(for: variables, using: regex, in: self)
    }

    @available(iOS 16.0, *)
    private func newMatches(for variables: Set<String>, using regex: String, in text: String) throws(JournalError) -> [[String: String]] {
        var result = [[String: String]]()
        let matches = text.matches(of: try JournalError.wrap(Regex(regex), localizedDescription: makeErrorDescription(regex: regex)))
        for match in matches {
            var dictMatch = [String: String]()
            for variable in variables {
                guard let value = match[variable]?.substring else { continue }
                dictMatch[variable] = String(value)
            }
            result.append(dictMatch)
        }
        return result
    }

    private func makeErrorDescription(regex: String) -> String {
        "Wrong regex `\(regex)`."
    }
}
