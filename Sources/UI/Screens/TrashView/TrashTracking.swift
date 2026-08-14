struct TrashTracking {
    static var screen: some TrackingEvent { ScreenEvent(name: "trash") }

    enum Event {
        static var noteRecovered: some TrackingEvent { ActionEvent(name: "note_recovered_from_trash", properties: nil) }
        static var notePermanentlyDeleted: some TrackingEvent { ActionEvent(name: "note_permanently_deleted", properties: nil) }
    }
}
