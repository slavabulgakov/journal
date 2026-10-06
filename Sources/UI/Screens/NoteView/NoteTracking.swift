struct NoteTracking {
    enum Screen {
        static var notesList: some TrackingEvent { ScreenEvent(name: "notes_list") }
        static var note: some TrackingEvent { ScreenEvent(name: "note") }
        static var addNote: some TrackingEvent { ScreenEvent(name: "add_note") }
    }

    enum Event {
        static var created: some TrackingEvent { ActionEvent(name: "note_created", properties: nil) }
        static var saved: some TrackingEvent { ActionEvent(name: "note_saved", properties: nil) }
        static var editingStarted: some TrackingEvent { ActionEvent(name: "note_editing_started", properties: nil) }
        static var creationCancelled: some TrackingEvent { ActionEvent(name: "note_creation_cancelled", properties: nil) }
        static var editingCancelled: some TrackingEvent { ActionEvent(name: "note_editing_cancelled", properties: nil) }
        static var fieldAdded: some TrackingEvent { ActionEvent(name: "note_field_added", properties: nil) }
        static var moved: some TrackingEvent { ActionEvent(name: "note_moved", properties: nil) }
        static var movedToTrash: some TrackingEvent { ActionEvent(name: "note_moved_to_trash", properties: nil) }
    }
}
