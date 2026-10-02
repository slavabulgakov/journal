struct HelpTracking {
    static var screen: some TrackingEvent { ScreenEvent(name: "help_screen_viewed") }

    enum Event {
        static func buttonClicked(tag: Help.Tag?) -> some TrackingEvent {
            let properties: [String: Any&Sendable]? = tag.map { t in
                ["tag": t.rawValue]
            }
            return ActionEvent(name: "help_button_clicked", properties: properties)
        }

        static func contentViewed(topicID: String) -> some TrackingEvent {
            ActionEvent(name: "help_content_viewed", properties: ["topic_id": topicID])
        }
    }
}
