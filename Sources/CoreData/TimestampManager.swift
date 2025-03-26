import Foundation

struct TimestampManager {
    private let defaults = UserDefaults.appGroup
    let uniqueKey: String

    func lastCommonTimestamp(for authors: [TransactionAuthor]) -> Date? {
        let sevenDaysAgo = Date().addingTimeInterval(-7 * 24 * 60 * 60)
        let timestamp = authors.compactMap { lastTimestamp(for: $0) }.min() ?? sevenDaysAgo
        return max(timestamp, sevenDaysAgo)
    }

    func lastTimestamp(for author: TransactionAuthor) -> Date? {
        let key = key(for: author)
        return defaults.object(forKey: key) as? Date
    }

    func updateLastTimestamp(for author: TransactionAuthor, to newDate: Date?) {
        let key = key(for: author)
        defaults.set(newDate, forKey: key)
    }

    private func key(for author: TransactionAuthor) -> String {
        uniqueKey + "." + author.rawValue
    }
}
