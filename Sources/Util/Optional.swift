extension Optional {
    func unwrap(path: String = #file, line: Int = #line, function: String = #function) throws -> Wrapped {
        switch self {
        case .some(let wrapped): return wrapped
        case .none: throw JournalError.unexpected(path: path, line: line, function: function)
        }
    }
}
