struct RecentActionsTracking {
    static var screen: some TrackingEvent { ScreenEvent(name: "recent_actions") }

    @MainActor
    enum Event {
        static var executed: some TrackingEvent {
            ActionEvent(name: "recent_action_executed", properties: nil)
        }

        static var openNote: some TrackingEvent {
            ActionEvent(name: "recent_action_open_note_clicked", properties: nil)
        }

        static func delete(count: Int) -> some TrackingEvent {
            ActionEvent(name: "recent_action_deleted", properties: ["count": count])
        }
    }
}
