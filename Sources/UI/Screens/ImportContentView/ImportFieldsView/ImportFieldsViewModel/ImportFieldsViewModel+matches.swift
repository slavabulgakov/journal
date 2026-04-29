extension ImportFieldsViewModel {
    func matches(in text: String, using customFieldDefinition: CustomFieldDefinition) throws(JournalError) -> [[String: String]] {
        let matches = try extractMatches(in: text, using: customFieldDefinition)
        return try transform(valuesIn: matches, using: customFieldDefinition)
    }

    private func extractMatches(in text: String, using customFieldDefinition: CustomFieldDefinition) throws(JournalError) -> [[String: String]] {
        var result = Set<[String: String]>()
        let variables = Set(customFieldDefinition.regexes.flatMap(\.namedCapturingGroup)).intersection(customFieldDefinition.actions.variables)
        for regex in customFieldDefinition.regexes {
            let matches = try text.matches(for: variables, using: regex)
            log(log: "Custom Field Definition `\(customFieldDefinition.name)`, regex: `\(regex)`, variables: `\(variables)`, matches: `\(matches)`, text: `\(text)`")
            result.formUnion(matches)
        }
        return Array(result)
    }

    private func transform(valuesIn matches: [[String: String]], using customFieldDefinition: CustomFieldDefinition) throws(JournalError) -> [[String: String]] {
        var result = [[String: String]]()
        for match in matches {
            var transformed = [String: String]()
            for (variable, value) in match {
                transformed[variable] = if let variableTransforms = customFieldDefinition.transformConfig[variable] {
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
            transformedValue = try transformedValue.transform(regex: transformation.regex, pattern: transformation.pattern) ?? transformedValue
        }
        return transformedValue
    }
}
