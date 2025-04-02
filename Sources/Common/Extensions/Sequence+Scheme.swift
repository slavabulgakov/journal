import Foundation

extension Sequence where Element == ActionLink.Scheme {
    var variables: Set<String> {
        Set(flatMap(\.urlPattern.variables))
    }
}
