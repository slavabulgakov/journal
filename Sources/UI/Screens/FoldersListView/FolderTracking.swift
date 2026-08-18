struct FolderTracking {
    enum Screen {
        static var foldersList: some TrackingEvent { ScreenEvent(name: "folders_list") }
        static var folderSettings: some TrackingEvent { ScreenEvent(name: "folder_settings") }
    }

    enum Event {
        static var created: some TrackingEvent { ActionEvent(name: "folder_created", properties: nil) }
        static var updated: some TrackingEvent { ActionEvent(name: "folder_updated", properties: nil) }
        static var templateSet: some TrackingEvent { ActionEvent(name: "folder_template_set", properties: nil) }
        static var templateRemoved: some TrackingEvent { ActionEvent(name: "folder_template_removed", properties: nil) }
    }
}
