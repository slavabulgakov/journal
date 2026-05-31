extension ImportFieldsViewModel {
    func matches(in text: String, using customFieldDefinition: CustomFieldDefinition) throws(JournalError) -> [[String: String]] {
        try extractMatches(in: text, using: customFieldDefinition)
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

    func extractPhoneNumbers(in text: String, using customFieldDefinition: CustomFieldDefinition) throws(JournalError) -> [String] {
        var result = Set<String>()
        for regex in customFieldDefinition.regexes {
            let regex = try JournalError.wrap(Regex(regex), localizedDescription: "Wrong regex `\(regex)`.")
            let matches = text.matches(of: regex)
            for match in matches {
                let value = String(text[match.range]).trimmingCharacters(in: .whitespacesAndNewlines)
                if let phoneNumber = value.normalizedPhoneNumber {
                    result.insert(phoneNumber)
                }
            }
        }
        return Array(result)
    }
}
