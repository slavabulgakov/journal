import Foundation

extension Sequence where Element == CustomFieldDefinition.Action {
    var variables: Set<String> {
        Set(flatMap(\.urlTemplate.variables))
    }
}
