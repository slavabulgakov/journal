import Foundation

extension MainActor {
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
