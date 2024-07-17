import Foundation

extension String {
    var variables: Set<String> {
        let variables = variables(pattern: "<[a-zA-Z0-9]+>").map({ $0.trimmingCharacters(in: ["<", ">"]) })
        return Set(variables)
    }

    var namedCapturingGroup: Set<String> {
        let variables = variables(pattern: "\\?<[a-zA-Z0-9]+>")
            .union(variables(pattern: "\\?'[a-zA-Z0-9]+'"))
            .union(variables(pattern: "\\?P<[a-zA-Z0-9]+>"))
            .map({ $0.trimmingCharacters(in: ["<", ">", "'", "?", "P"]) })
        return Set(variables)
    }

    private func variables(pattern: String) -> Set<String> {
        if #available(iOS 16.0, *) {
            newVariables(pattern: pattern)
        } else {
            oldVariables(pattern: pattern)
        }
    }

    @available(iOS, obsoleted: 16.0)
    private func oldVariables(pattern: String) -> Set<String> {
        let stringRange = NSRange(location: 0, length: utf16.count)
        let matches = try! NSRegularExpression(pattern: pattern, options: .anchorsMatchLines)
            .matches(in: self, range: stringRange)
        var result = Set<String>()
        for match in matches {
            for rangeIndex in 0 ..< match.numberOfRanges {
                let range = match.range(at: rangeIndex)
                guard !NSEqualRanges(range, NSMakeRange(NSNotFound, 0)) else { continue }
                let string = (self as NSString).substring(with: range)
                result.insert(string)
            }
        }
        return result
    }

    @available(iOS 16.0, *)
    private func newVariables(pattern: String) -> Set<String> {
        let regex = try! Regex(pattern)
        return Set(matches(of: regex).map({ String(self[$0.range]) }))
    }
}
