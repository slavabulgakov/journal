import Foundation

extension Sequence where Element == Scheme {
    var maxNodesCount: Int {
        var maxCount = 0
        let regex = try! NSRegularExpression(pattern: "<[a-zA-Z0-9]+>")
        for scheme in self {
            let url = scheme.url
            let matches = regex.matches(in: url, range: NSRange(location: 0, length: url.count))
            maxCount = Swift.max(matches.count, maxCount)
        }
        return maxCount
    }
}
