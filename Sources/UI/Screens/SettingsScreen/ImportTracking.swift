struct ImportTracking {
    enum Screen {
        static var settings: some TrackingEvent { ScreenEvent(name: "settings") }
        static var importFields: some TrackingEvent { ScreenEvent(name: "import_fields") }
    }

    enum Event {
        static var fromTextStarted: some TrackingEvent { ActionEvent(name: "import_from_text_started", properties: nil) }
        static var fromPasteboardStarted: some TrackingEvent { ActionEvent(name: "import_from_pasteboard_started", properties: nil) }
        static var fromSearchStarted: some TrackingEvent { ActionEvent(name: "import_from_search_started", properties: nil) }
        static var fromCameraStarted: some TrackingEvent { ActionEvent(name: "import_from_camera_started", properties: nil) }
        static var fromFilesStarted: some TrackingEvent { ActionEvent(name: "import_from_files_started", properties: nil) }
        static var fildStarted: some TrackingEvent { ActionEvent(name: "import_fild_started", properties: nil) }
        static var saved: some TrackingEvent { ActionEvent(name: "import_saved", properties: nil) }
        static var cancelled: some TrackingEvent { ActionEvent(name: "import_cancelled", properties: nil) }
    }
}
