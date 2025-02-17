extension Optional {
    func unwrap(path: String = #file, line: Int = #line, function: String = #function) throws(JournalError) -> Wrapped {
        switch self {
        case .some(let wrapped): return wrapped
        case .none:
            throw JournalError.unexpected(
                reason: "Unexpected nil for \(type(of: self))",
                path: path,
                line: line,
                function: function
            )
        }
    }
}
