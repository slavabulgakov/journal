import Darwin.os.lock

public extension os_unfair_lock_t {
    /// Allocates and initializes an `os_unfair_lock_t`
    ///
    /// This needs to be destroyed later using `destroy()`
    init() {
        self.init(Self.allocate(capacity: 1))
        initialize(to: os_unfair_lock_s())
    }

    /// Deinitializes and deallocates the lock.
    func destroy() {
        deinitialize(count: 1)
        deallocate()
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

    @inlinable
    func assertLocked() {
        os_unfair_lock_assert_owner(self)
    }

    @inlinable
    func assertUnlocked() {
        os_unfair_lock_assert_not_owner(self)
    }
}
