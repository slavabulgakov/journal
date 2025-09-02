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
        if #available(iOS 16.0, *) {
            try newMatches(for: variables, using: regex, in: self)
        } else {
            try oldMatches(for: variables, using: regex, in: self)
        }
    }

    @available(iOS, obsoleted: 16.0)
    private func oldMatches(for variables: Set<String>, using regex: String, in text: String) throws(JournalError) -> [[String: String]] {
        let regex = try JournalError.wrap(NSRegularExpression(pattern: regex, options: .anchorsMatchLines), localizedDescription: makeErrorDescription(regex: regex))
        let stringRange = NSRange(location: 0, length: text.utf16.count)
        let matches = regex.matches(in: text, range: stringRange)
        var result = [[String: String]]()
        for match in matches {
            var dictMatch = [String: String]()
            for variable in variables {
                let range = match.range(withName: variable)
                guard !NSEqualRanges(range, NSMakeRange(NSNotFound, 0)) else { continue }
                let value = (text as NSString).substring(with: range)
                dictMatch[variable] = String(value)
            }
            result.append(dictMatch)
        }

        return result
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
        "Wrong regex `\(regex)`. Please remove or fix it in Action Link."
    }
}
