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
        newVariables(pattern: pattern)
    }

    @available(iOS 16.0, *)
    private func newVariables(pattern: String) -> Set<String> {
        let regex = try! Regex(pattern)
        return Set(matches(of: regex).map({ String(self[$0.range]) }))
    }
}
