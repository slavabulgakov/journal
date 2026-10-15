struct ImportTracking {
    enum Screen {
        static var settings: some TrackingEvent { ScreenEvent(name: "settings") }
        static var importFields: some TrackingEvent { ScreenEvent(name: "import_fields") }
    }

    enum Event {
        static var fromText: some TrackingEvent { ActionEvent(name: "import_from_text", properties: nil) }
        static var startByImportFromPasteboard: some TrackingEvent { ActionEvent(name: "start_app_by_import_from_pasteboard", properties: nil) }
        static var fromPasteboard: some TrackingEvent { ActionEvent(name: "import_from_pasteboard", properties: nil) }
        static var startByImportFromSearch: some TrackingEvent { ActionEvent(name: "start_app_by_import_from_search", properties: nil) }
        static var startByImportFromCamera: some TrackingEvent { ActionEvent(name: "start_app_by_import_from_camera", properties: nil) }
        static var fromCamera: some TrackingEvent { ActionEvent(name: "import_from_camera", properties: nil) }
        static var fromFiles: some TrackingEvent { ActionEvent(name: "import_from_files", properties: nil) }
        static var fromPhotos: some TrackingEvent { ActionEvent(name: "import_from_photos", properties: nil) }
        static var fromFild: some TrackingEvent { ActionEvent(name: "import_fild", properties: nil) }
        static var saved: some TrackingEvent { ActionEvent(name: "import_saved", properties: nil) }
        static var cancelled: some TrackingEvent { ActionEvent(name: "import_cancelled", properties: nil) }
    }
}
