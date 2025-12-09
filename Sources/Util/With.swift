@inlinable
public func with<T>(_ initial: T, configure: (inout T) throws -> Void) rethrows -> T {
    var value = initial
    try configure(&value)
    return value
}
