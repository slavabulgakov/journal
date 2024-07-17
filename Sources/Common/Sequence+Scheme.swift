import Foundation

extension Sequence where Element == Scheme {
    var variables: Set<String> {
        Set(flatMap(\.urlPattern.variables))
    }
}
