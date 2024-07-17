import Foundation

extension DataExtractorViewModel {
    func values(forVariables variables: Set<String>, text: String, regex: String) throws -> [String: Set<String>] {
        do {
            if #available(iOS 16.0, *) {
                return try newValues(forVariables: variables, text: text, regex: regex)
            } else {
                return try oldValues(forVariables: variables, text: text, regex: regex)
            }
        } catch {
            throw JournalError.unexpected(localizedDescription: "Wrong regex `\(regex)`. Please remove or fix it in Action Link.", originalError: error)
        }
    }

    @available(iOS, obsoleted: 16.0)
    private func oldValues(forVariables variables: Set<String>, text: String, regex: String) throws -> [String: Set<String>] {
        let regex = try NSRegularExpression(pattern: regex, options: .anchorsMatchLines)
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
    private func newValues(forVariables variables: Set<String>, text: String, regex: String) throws -> [String: Set<String>] {
        var result = [String: Set<String>]()
        for match in text.matches(of: try Regex(regex)) {
            for variable in variables {
                guard let value = match[variable]?.substring else { continue }
                result[variable] = (result[variable] ?? []).union([String(value)])
            }
        }
        return result
    }
}
