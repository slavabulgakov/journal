extension Optional {
    func unwrap(path: String = #file, line: Int = #line, function: String = #function) throws -> Wrapped {
        switch self {
        case .some(let wrapped): return wrapped
        case .none: throw SourceLocationError(path: path, line: line, function: function, error: JournalError.unexpected("Should not be nil"))
        }
    }
}
