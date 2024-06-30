import Foundation

extension DataExtractorViewModel {
    

    func values(forNamedGroups namedGroups: [String], text: String, regex: String) throws -> [String: [String]] {
        do {
            if #available(iOS 16.0, *) {
                return try newValues(forNamedGroups: namedGroups, text: text, regex: regex)
            } else {
                return try oldValues(forNamedGroups: namedGroups, text: text, regex: regex)
            }
        } catch {
            throw JournalError.unexpected(localizedDescription: "Wrong regex `\(regex)`. Please remove or fix it in Action Link.", originalError: error)
        }
    }

    @available(iOS, obsoleted: 16.0)
    private func oldValues(forNamedGroups namedGroups: [String], text: String, regex: String) throws -> [String: [String]] {
        let regex = try NSRegularExpression(pattern: regex, options: .anchorsMatchLines)
        let stringRange = NSRange(location: 0, length: text.utf16.count)
        let matches = regex.matches(in: text, range: stringRange)
        var result = [String: [String]]()
        for name in namedGroups {
            for match in matches {
                let range = match.range(withName: name)
                guard !NSEqualRanges(range, NSMakeRange(NSNotFound, 0)) else { continue }
                let string = (text as NSString).substring(with: range)
                result[name] = (result[name] ?? []) + [string]
            }
        }

        return result
    }

    @available(iOS 16.0, *)
    private func newValues(forNamedGroups namedGroups: [String], text: String, regex: String) throws -> [String: [String]] {
        var result = [String: [String]]()
        for match in text.matches(of: try Regex(regex)) {
            for name in namedGroups {
                guard let value = match[name]?.substring else { continue }
                result[name] = (result[name] ?? []) + [String(value)]
            }
        }
        return result
    }
}
