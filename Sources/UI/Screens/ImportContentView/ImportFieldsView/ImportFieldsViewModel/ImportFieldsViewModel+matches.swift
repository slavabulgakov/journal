extension ImportFieldsViewModel {
    func matches(in text: String, using actionLink: CustomFieldDefinition) throws(JournalError) -> [[String: String]] {
        let matches = try extractMatches(in: text, using: actionLink)
        return try transform(valuesIn: matches, using: actionLink)
    }

    private func extractMatches(in text: String, using actionLink: CustomFieldDefinition) throws(JournalError) -> [[String: String]] {
        var result = Set<[String: String]>()
        let variables = Set(actionLink.regexes.flatMap(\.namedCapturingGroup)).intersection(actionLink.schemes.variables)
        for regex in actionLink.regexes {
            let matches = try text.matches(for: variables, using: regex)
            log(log: "action link `\(actionLink.name)`, regex: `\(regex)`, variables: `\(variables)`, matches: `\(matches)`, text: `\(text)`")
            result.formUnion(matches)
        }
        return Array(result)
    }

    private func transform(valuesIn matches: [[String: String]], using actionLink: CustomFieldDefinition) throws(JournalError) -> [[String: String]] {
        var result = [[String: String]]()
        for match in matches {
            var transformed = [String: String]()
            for (variable, value) in match {
                transformed[variable] = if let variableTransforms = actionLink.transformConfig[variable] {
                    try transform(value: value, by: variableTransforms.transforms)
                } else {
                    value
                }
            }
            result.append(transformed)
        }
        return result
    }

    private func transform(value: String, by transforms: [CustomFieldDefinition.Transform]) throws(JournalError) -> String {
        var transformedValue = value
        for transformation in transforms {
            transformedValue = try value.transform(regex: transformation.regex, pattern: transformation.pattern) ?? value
        }
        return transformedValue
    }
}
