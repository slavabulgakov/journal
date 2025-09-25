import Foundation

@available(iOS, deprecated: 16, message: "Replace with OSAllocatedUnfairLock")
public struct ManagedCriticalState<State>: @unchecked Sendable {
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
    /// must ensure the Sendable contract is upheld manually. That means
    /// there must be no more reference to the initial value after it was passed
    /// in here.
    ///
    /// Non-sendable content from `State` should not be allowed
    /// to escape from the lock.
    ///
    /// - Parameter initial: An initial value to store that will be
    ///  protected under the lock.
    public init(_ initial: sending State) {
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

public extension ManagedCriticalState where State: Sendable {
    /// Direct access to the `Sendable` state.
    ///
    /// - Note: Use `withLock` to modify the state.
    @inlinable
    var state: State {
        withLock { $0 }
    }
}
