import Foundation

extension String {
    var tags: [String] {
        if #available(iOS 16.0, *) {
            return newNamedGroups
        } else {
            return oldNamedGroups
        }
    }

    @available(iOS, obsoleted: 16.0)
    private var oldNamedGroups: [String] {
        let stringRange = NSRange(location: 0, length: utf16.count)
        let pattern = "<[a-zA-Z0-9]+>"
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
        return result.map { $0.trimmingCharacters(in: ["<", ">"]) }
    }

    @available(iOS 16.0, *)
    private var newNamedGroups: [String] {
        let pattern = try! Regex("<[a-zA-Z0-9]+>")
        return matches(of: pattern).map({ String(self[$0.range]).trimmingCharacters(in: ["<", ">"]) })
    }
}
