import Foundation

extension String {
    var variables: [String] {
        let pattern = "<[a-zA-Z0-9]+>"
        let variables: [String]
        if #available(iOS 16.0, *) {
            variables = newVariables(pattern: pattern)
        } else {
            variables = oldVariables(pattern: pattern)
        }
        return variables.map({ $0.trimmingCharacters(in: ["<", ">"]) })
    }

    @available(iOS, obsoleted: 16.0)
    private func oldVariables(pattern: String) -> [String] {
        let stringRange = NSRange(location: 0, length: utf16.count)
        let matches = try! NSRegularExpression(pattern: pattern, options: .anchorsMatchLines)
            .matches(in: self, range: stringRange)
        var result = [String]()
        for match in matches {
            for rangeIndex in 0 ..< match.numberOfRanges {
                let range = match.range(at: rangeIndex)
                guard !NSEqualRanges(range, NSMakeRange(NSNotFound, 0)) else { continue }
                let string = (self as NSString).substring(with: range)
                result.append(string)
            }
        }
        return result
    }

    @available(iOS 16.0, *)
    private func newVariables(pattern: String) -> [String] {
        let regex = try! Regex(pattern)
        return matches(of: regex).map({ String(self[$0.range]) })
    }
}
