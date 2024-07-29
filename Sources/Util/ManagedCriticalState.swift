import Foundation

/// An `ManagedCriticalState` is a wrapper around an `os_unfair_lock` that locks
/// around accesses to a stored object.
///
/// In Swift, `os_unfair_lock` is unsafe to use directly with `&` because, as
/// a value type, its instances do not have stable addresses. This wrapper avoids
/// that pitfall - despite being a `struct`, it isn't a value type, as copied
/// instances control the same underlying lock allocation.
///
/// Prefer storing state protected by the lock in `State`. Containing locked state
/// inside the lock helps track what is protected state and provides a scope
/// where it is safe to access that state.
///
/// If you are using a lock from asynchronous contexts only,
/// prefer using an actor instead.
///
/// Use `OSAllocatedUnfairLock` once we drop iOS 15 support.
@available(iOS, deprecated: 16, message: "Replace with OSAllocatedUnfairLock")
public struct ManagedCriticalState<State> {
    typealias Lock = os_unfair_lock
    private final class LockedBuffer: ManagedBuffer<State, Lock> {
        deinit {
            withUnsafeMutablePointerToElements { _ = $0.deinitialize(count: 1) }
        }
    }

    private let buffer: ManagedBuffer<State, Lock>

    /// Initialize an ManagedCriticalState with a non-sendable lock-protected
    /// `initial` state.
    ///
    /// By initializing with a non-sendable type, the owner of this structure
    /// must ensure the Sendable contract is upheld manually.
    /// Non-sendable content from `State` should not be allowed
    /// to escape from the lock.
    ///
    /// - Parameter initial: An initial value to store that will be
    ///  protected under the lock.
    public init(_ initial: State) {
        buffer = LockedBuffer.create(minimumCapacity: 1) { buffer in
            buffer.withUnsafeMutablePointerToElements { $0.initialize(to: os_unfair_lock_s()) }
            return initial
        }
    }

    @usableFromInline
    func withCriticalRegion<R>(_ critical: (inout State) throws -> R) rethrows -> R {
        try buffer.withUnsafeMutablePointers { header, lock in
            try lock.locked {
                try critical(&header.pointee)
            }
        }
    }

    ///  Perform a sendable closure while holding this lock.
    ///
    /// - Parameter body: A sendable closure to invoke while holding this lock.
    /// - Returns: The sendable return value of `body`.
    /// - Throws: Anything thrown by `body`.
    @inlinable
    public func withLock<R>(_ body: @Sendable (inout State) throws -> R) rethrows -> R where R: Sendable {
        try withCriticalRegion(body)
    }
}

extension ManagedCriticalState: @unchecked Sendable where State: Sendable {}

public extension ManagedCriticalState where State: Sendable {
    /// Direct access to the `Sendable` state.
    ///
    /// - Note: Use `withLock` to modify the state.
    @inlinable
    var state: State {
        withLock { $0 }
    }
}
