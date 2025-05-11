extension ShareContenViewModel {
    func parse(text: String, actionLink: ActionLink) throws(JournalError) -> [String: [String]] {
        let variableValues = try parseVariableValues(from: text, actionLink: actionLink)
        return try transform(variableValues: variableValues, actionLink: actionLink)
    }

    private func parseVariableValues(from text: String, actionLink: ActionLink) throws(JournalError) -> [String: [String]] {
        var result = [String: [String]]()
        let variables = Set(actionLink.regexes.flatMap(\.namedCapturingGroup)).intersection(actionLink.schemes.variables)
        log(log: "\(variables)")
        for regex in actionLink.regexes {
            let variableValues = try values(forVariables: variables, text: text, regex: regex)
            log(log: "\(variableValues)")
            for (variable, values) in variableValues {
                result[variable] = (result[variable] ?? []) + values
            }
        }
        return result
    }

    private func transform(variableValues: [String: [String]], actionLink: ActionLink) throws(JournalError) -> [String: [String]] {
        var result = [String: [String]]()
        for (variable, values) in variableValues {
            result[variable] = if let transformations = actionLink.variablesTransformations.first(where: { $0.variable == variable }) {
                try transform(values: values, by: transformations.transformations)
            } else {
                values
            }
        }
        return result
    }

    private func transform(values: [String], by transformations: [ActionLink.Transformation]) throws(JournalError) -> [String] {
        var result = [String]()
        for value in values {
            for transformation in transformations {
                result.append(try transform(value: value, regex: transformation.regex, pattern: transformation.pattern) ?? value)
            }
        }
        return result
    }

    private func transform(value: String, regex: String, pattern: String) throws(JournalError) -> String? {
        let variables = regex.namedCapturingGroup
        let variablesValues = try values(forVariables: variables, text: value, regex: regex)
        let variablesWithOneValue = variablesValues.compactMapValues(\.first)
        guard variables.count == variablesWithOneValue.count else { return nil }
        return pattern.replaceVariablesByValues(variablesWithOneValue)
    }
}
