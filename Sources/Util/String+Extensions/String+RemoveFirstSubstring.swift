extension String {
    func removeFirstSubstring(_ substring: String) -> String {
        var string = self
        guard let range = string.range(of: substring) else { return string }
        string.removeSubrange(range)
        return string
    }
}
