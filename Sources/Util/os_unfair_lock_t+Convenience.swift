import Darwin.os.lock

public extension os_unfair_lock_t {
    /// Allocates and initializes an `os_unfair_lock_t`
    ///
    /// This needs to be destroyed later using `destroy()`
    init() {
        self.init(Self.allocate(capacity: 1))
        initialize(to: os_unfair_lock_s())
    }

    @inlinable
    func lock() {
        os_unfair_lock_lock(self)
    }

    @inlinable
    func unlock() {
        os_unfair_lock_unlock(self)
    }

    @inlinable
    func locked<T>(do block: () throws -> T) rethrows -> T {
        lock()
        defer { unlock() }

        return try block()
    }
}
