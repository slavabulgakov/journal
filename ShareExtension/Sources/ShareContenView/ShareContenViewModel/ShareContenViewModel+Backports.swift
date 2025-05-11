import Foundation

extension ShareContenViewModel {
    func values(forVariables variables: Set<String>, text: String, regex: String) throws(JournalError) -> [String: Set<String>] {
        if #available(iOS 16.0, *) {
            try newValues(forVariables: variables, text: text, regex: regex)
        } else {
            try oldValues(forVariables: variables, text: text, regex: regex)
        }
    }

    @available(iOS, obsoleted: 16.0)
    private func oldValues(forVariables variables: Set<String>, text: String, regex: String) throws(JournalError) -> [String: Set<String>] {
        let regex = try JournalError.wrap(NSRegularExpression(pattern: regex, options: .anchorsMatchLines), localizedDescription: makeErrorDescription(regex: regex))
        let stringRange = NSRange(location: 0, length: text.utf16.count)
        let matches = regex.matches(in: text, range: stringRange)
        var result = [String: Set<String>]()
        for variable in variables {
            for match in matches {
                let range = match.range(withName: variable)
                guard !NSEqualRanges(range, NSMakeRange(NSNotFound, 0)) else { continue }
                let value = (text as NSString).substring(with: range)
                result[variable] = (result[variable] ?? []).union([String(value)])
            }
        }

        return result
    }

    @available(iOS 16.0, *)
    private func newValues(forVariables variables: Set<String>, text: String, regex: String) throws(JournalError) -> [String: Set<String>] {
        var result = [String: Set<String>]()
        let matches = text.matches(of: try JournalError.wrap(Regex(regex), localizedDescription: makeErrorDescription(regex: regex)))
        for match in matches {
            for variable in variables {
                guard let value = match[variable]?.substring else { continue }
                result[variable] = (result[variable] ?? []).union([String(value)])
            }
        }
        return result
    }

    private func makeErrorDescription(regex: String) -> String {
        "Wrong regex `\(regex)`. Please remove or fix it in Action Link."
    }
}
