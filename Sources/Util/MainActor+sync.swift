import Foundation

extension MainActor {
    /// Synchronously run a `@MainActor` closure on the main thread and return the result.
    ///
    /// If called on the main thread will call the block immediately, otherwise will use `DispatchQueue.main.sync`
    @_unavailableFromAsync
    @inlinable
    static func sync<T: Sendable>(_ block: @Sendable @MainActor () throws -> T) rethrows -> T {
        if Thread.isMainThread {
            return try assumeIsolated(block)
        }

        return try DispatchQueue.main.sync {
            try assumeIsolated(block)
        }
    }
}
