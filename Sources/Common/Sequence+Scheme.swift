import Foundation

extension Sequence where Element == Scheme {
    var maxNodesCount: Int {
        var x = 0
        let regex = try! NSRegularExpression(pattern: "<\\d>")
        for scheme in self {
            let url = scheme.url
            x = Swift.max(regex.matches(in: url, range: NSRange(location: 0, length: url.count)).count, x)
        }
        return x
    }
}
