import Foundation

public extension MainActor {
    /// Call a `@MainActor` closure assuming that we are already switched to the main thread by some other means.
    ///
    /// Will crash if we are not on the main thread.
    ///
    /// This matches the implementation in the Swift standard library:
    /// https://github.com/apple/swift/blob/19271140ef6248aa9e9d6c10970b054a5d9b8cfc/stdlib/public/Concurrency/MainActor.swift#L136-L140
    @available(iOS, deprecated: 17, message: "Use MainActor.assumeIsolated on iOS 17 instead")
    @_unavailableFromAsync
    @inlinable
    nonisolated static func assumeOn<T>(_ block: @MainActor () throws -> T) rethrows -> T {
        if #available(macOS 14.0, iOS 17.0, watchOS 10.0, tvOS 17.0, *) {
            return try MainActor.assumeIsolated(block)
        }

        assert(Thread.isMainThread)
        return try withoutActuallyEscaping(block) { escapingClosure in
            try unsafeBitCast(escapingClosure, to: (() throws -> T).self)()
        }
    }

    /// Synchronously run a `@MainActor` closure on the main thread and return the result.
    ///
    /// If called on the main thread will call the block immediately, otherwise will use `DispatchQueue.main.sync`
    @_unavailableFromAsync
    @inlinable
    static func sync<T>(_ block: @Sendable @MainActor () throws -> T) rethrows -> T {
        if Thread.isMainThread {
            return try assumeOn(block)
        }

        return try DispatchQueue.main.sync {
            try assumeOn(block)
        }
    }
}
