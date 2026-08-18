struct FeedbackTracking {
    static var screen: some TrackingEvent { ScreenEvent(name: "feedback") }

    enum Event {
        static var sent: some TrackingEvent { ActionEvent(name: "feedback_sent", properties: nil) }
    }
}
