extension String {
    var normalizedPhoneNumber: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        let digits = trimmed.filter(\.isNumber)
        guard !digits.isEmpty else { return nil }
        if trimmed.first == "+" {
            return "+\(digits)"
        }
        return digits
    }
}
