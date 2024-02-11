extension Optional {
    func unwrap(path: String = #file, line: Int = #line, function: String = #function) throws -> Wrapped {
        switch self {
        case .some(let wrapped): return wrapped
        case .none: throw JournalError.unexpected(localizedDescription: "Should not be nil", path: path, line: line, function: function)
        }
    }
}
