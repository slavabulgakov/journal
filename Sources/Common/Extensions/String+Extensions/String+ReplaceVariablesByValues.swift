extension String {
    func replaceVariablesByValues(_ variableValues: [String: String]) -> String {
        var result = self
        for (variable, value) in variableValues {
            result = result.replacingOccurrences(of: "<\(variable)>", with: value)
        }
        return result
    }
}
