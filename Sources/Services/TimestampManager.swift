import Foundation
import os

final class TimestampManager: Sendable {
    struct State {
        let defaults = UserDefaults.appGroup
        var allKeys = [String]()
    }

    private let state = OSAllocatedUnfairLock(uncheckedState: State())
    private let rootKey = "TimestampManager"

    func registerKey(_ key: String) {
        state.withLock { state in
            state.allKeys.append(key)
        }
    }

    func oldestTimestamp() -> Date? {
        state.withLock { state in
            let sevenDaysAgo = Date().addingTimeInterval(-7 * 24 * 60 * 60)
            let timestamp = state.allKeys.compactMap { lastTimestamp(for: $0, state: state) }.min() ?? sevenDaysAgo
            return max(timestamp, sevenDaysAgo)
        }
    }

    func lastTimestamp(for key: String) -> Date? {
        state.withLock { state in
            lastTimestamp(for: key, state: state)
        }
    }

    private func lastTimestamp(for key: String, state: State) -> Date? {
        precondition(state.allKeys.contains(key))
        return state.defaults.object(forKey: makeKey(for: key)) as? Date
    }

    func updateLastTimestamp(for key: String, to newDate: Date?) {
        state.withLock { state in
            precondition(state.allKeys.contains(key))
            state.defaults.set(newDate, forKey: makeKey(for: key))
        }
    }

    private func makeKey(for key: String) -> String {
        rootKey + "." + key
    }
}
