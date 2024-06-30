import Foundation

extension DataExtractorViewModel {
    func namedGroups(ofRegex regex: String) -> [String] {
        if #available(iOS 16.0, *) {
            return newNamedGroups(ofRegex: regex)
        } else {
            return oldNamedGroups(ofRegex: regex)
        }
    }

    @available(iOS, obsoleted: 16.0)
    private func oldNamedGroups(ofRegex regex: String) -> [String] {
        let stringRange = NSRange(location: 0, length: regex.utf16.count)
        let pattern = "<[a-zA-Z0-9]+>"
        let matches = try! NSRegularExpression(pattern: pattern, options: .anchorsMatchLines)
            .matches(in: regex, range: stringRange)
        var result = [String]()
        for match in matches {
            for rangeIndex in 0 ..< match.numberOfRanges {
                let range = match.range(at: rangeIndex)
                guard !NSEqualRanges(range, NSMakeRange(NSNotFound, 0)) else { continue }
                let string = (regex as NSString).substring(with: range)
                result.append(string)
            }
        }
        return result.map { $0.trimmingCharacters(in: ["<", ">"]) }
    }

    @available(iOS 16.0, *)
    private func newNamedGroups(ofRegex regex: String) -> [String] {
        let pattern = try! Regex("<[a-zA-Z0-9]+>")
        return regex.matches(of: pattern).map({ String(regex[$0.range]).trimmingCharacters(in: ["<", ">"]) })
    }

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
