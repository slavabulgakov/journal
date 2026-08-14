struct CustomFieldDefinitionTracking {
    static var listScreen: some TrackingEvent { ScreenEvent(name: "custom_field_definitions_list") }
    static var screen: some TrackingEvent { ScreenEvent(name: "custom_field_definition") }
    static var galleryScreen: some TrackingEvent { ScreenEvent(name: "custom_field_definitions_gallery") }

    enum Event {
        static var created: some TrackingEvent { ActionEvent(name: "custom_field_definition_created", properties: nil) }
        static var updated: some TrackingEvent { ActionEvent(name: "custom_field_definition_updated", properties: nil) }
        static var deleted: some TrackingEvent { ActionEvent(name: "custom_field_definition_deleted", properties: nil) }
        static var exported: some TrackingEvent { ActionEvent(name: "custom_field_definition_exported", properties: nil) }
        static var actionSaved: some TrackingEvent { ActionEvent(name: "custom_field_action_saved", properties: nil) }
        static var regexAdded: some TrackingEvent { ActionEvent(name: "custom_field_regex_added", properties: nil) }
        static var regexEdited: some TrackingEvent { ActionEvent(name: "custom_field_regex_edited", properties: nil) }
        static var regexDeleted: some TrackingEvent { ActionEvent(name: "custom_field_regex_deleted", properties: nil) }
    }
}
