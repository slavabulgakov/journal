import Foundation

extension Sequence where Element == Scheme {
    var variables: [String] {
        var variables = Set<String>()
        for scheme in self {
            for variable in scheme.url.variables {
                variables.insert(variable)
            }
        }
        return Array(variables)
    }
}
