extension Optional {
    public func unwrap(_ throwError: Error = "Should not be nil") throws -> Wrapped {
        switch self {
        case .some(let wrapped): return wrapped
        case .none: throw throwError
        }
    }
}
