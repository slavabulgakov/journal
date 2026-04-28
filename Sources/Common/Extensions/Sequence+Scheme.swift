import Foundation

extension Sequence where Element == CustomFieldDefinition.Scheme {
    var variables: Set<String> {
        Set(flatMap(\.urlPattern.variables))
    }
}
