extension Optional {
    func unwrap(_ throwError: JournalError = .unexpected("Should not be nil")) throws -> Wrapped {
        switch self {
        case .some(let wrapped): return wrapped
        case .none: throw throwError
        }
    }
}
