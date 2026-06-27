import Foundation

struct RecentActionsListItem: Identifiable {
    var id: GroupingKey { key }
    var key: GroupingKey
    var actions: [ActionEntry]
    var noteTitle: String { action.noteTitle }
    var action: ActionEntry

    var actionTitle: String {
        var title = action.title
        if actions.count > 1 {
            title += " (\(actions.count))"
        }
        return title
    }

    var date: String {
        switch key.dateType {
        case .today: DateFormatter.HHmm.string(from: key.date)
        case .yesterday: "Yesterday"
        case .weekday: DateFormatter.EEEE.string(from: key.date)
        case .date: DateFormatter.ddMMyyyy.string(from: key.date)
        }
    }

    init?(key: GroupingKey, actions: [ActionEntry]) {
        guard let action = actions.first else { return nil }
        self.key = key
        self.action = action
        self.actions = actions
    }

    static func makeItems<S: Sequence>(actions: S) -> [Self] where S.Element == ActionEntry {
        Dictionary(grouping: actions, by: { GroupingKey(date: $0.created, payload: $0.payload) })
            .compactMap(RecentActionsListItem.init)
            .sorted { $0.key.date > $1.key.date }
    }
}

extension RecentActionsListItem {
    struct GroupingKey: Hashable, Equatable {
        fileprivate enum DateType {
            case today
            case yesterday
            case weekday
            case date
        }
        var date: Date
        var payload: URL
        fileprivate var dateType: DateType {
            makeDateType(date)
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(dateType)
            hasher.combine(payload)
        }

        static func == (lhs: GroupingKey, rhs: GroupingKey) -> Bool {
            lhs.dateType == rhs.dateType && lhs.payload == rhs.payload
        }

        private func makeDateType(_ date: Date) -> DateType {
            let calendar = Calendar.current
            let now = Date()

            if calendar.isDateInToday(date) {
                return .today
            }

            if calendar.isDateInYesterday(date) {
                return .yesterday
            }

            let daysAgo = calendar.dateComponents([.day], from: date, to: now).day ?? 0
            if daysAgo < 7 {
                return .weekday
            }

            return .date
        }
    }
}
