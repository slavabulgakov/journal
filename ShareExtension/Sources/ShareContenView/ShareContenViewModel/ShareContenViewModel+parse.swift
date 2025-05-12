extension ShareContenViewModel {
    func matches(in text: String, using actionLink: ActionLink) throws(JournalError) -> [[String: String]] {
        let matches = try extractMatches(in: text, using: actionLink)
        return try transform(valuesIn: matches, using: actionLink)
    }

    private func extractMatches(in text: String, using actionLink: ActionLink) throws(JournalError) -> [[String: String]] {
        var result = Set<[String: String]>()
        let variables = Set(actionLink.regexes.flatMap(\.namedCapturingGroup)).intersection(actionLink.schemes.variables)
        log(log: "\(variables)")
        for regex in actionLink.regexes {
            let matches = try matches(for: variables, using: regex, in: text)
            log(log: "\(matches)")
            result.formUnion(matches)
        }
        return Array(result)
    }

    private func transform(valuesIn matches: [[String: String]], using actionLink: ActionLink) throws(JournalError) -> [[String: String]] {
        var result = [[String: String]]()
        for match in matches {
            var transformed = [String: String]()
            for (variable, value) in match {
                transformed[variable] = if let transformations = actionLink.variablesTransformations.first(where: { $0.variable == variable }) {
                    try transform(value: value, by: transformations.transformations)
                } else {
                    value
                }
            }
            result.append(transformed)
        }
        return result
    }

    private func transform(value: String, by transformations: [ActionLink.Transformation]) throws(JournalError) -> String {
        var transformedValue = value
        for transformation in transformations {
            transformedValue = try transform(value: value, regex: transformation.regex, pattern: transformation.pattern) ?? value
        }
        return transformedValue
    }

    private func transform(value: String, regex: String, pattern: String) throws(JournalError) -> String? {
        let variables = regex.namedCapturingGroup
        let matches = try matches(for: variables, using: regex, in: value)
        for match in matches {
            if variables.count == match.count {
                return pattern.replaceVariablesByValues(match)
            }
        }
        return nil
    }
}
