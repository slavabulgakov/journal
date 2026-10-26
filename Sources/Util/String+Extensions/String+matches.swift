import Foundation

extension String {
    func matches(for variables: Set<String>, using regex: String) throws(JournalError) -> [[String: String]] {
        var result = [[String: String]]()
        let matches = matches(of: try JournalError.wrap(Regex(regex), localizedDescription: makeErrorDescription(regex: regex)))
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
        String(localized: "Wrong regular expression `\(regex)`.")
    }
}
