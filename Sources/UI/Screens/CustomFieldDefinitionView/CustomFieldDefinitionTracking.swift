struct CustomFieldDefinitionTracking {
    enum Screen {
        static var list: some TrackingEvent { ScreenEvent(name: "custom_field_definitions_list") }
        static var add: some TrackingEvent { ScreenEvent(name: "custom_field_definition_add") }
        static var edit: some TrackingEvent { ScreenEvent(name: "custom_field_definition_edit") }
        static var `import`: some TrackingEvent { ScreenEvent(name: "custom_field_definition_import") }
        static var gallery: some TrackingEvent { ScreenEvent(name: "custom_field_definitions_gallery") }
    }

    enum Event {
        static var add: some TrackingEvent { ActionEvent(name: "custom_field_definition_add_clicked", properties: nil) }
        static var created: some TrackingEvent { ActionEvent(name: "custom_field_definition_created", properties: nil) }
        static var updated: some TrackingEvent { ActionEvent(name: "custom_field_definition_updated", properties: nil) }
        static var deleted: some TrackingEvent { ActionEvent(name: "custom_field_definition_deleted", properties: nil) }
        static var exported: some TrackingEvent { ActionEvent(name: "custom_field_definition_exported", properties: nil) }
        static var openField: some TrackingEvent { ActionEvent(name: "custom_field_definition_row_clicked", properties: nil) }
        static var actionSaved: some TrackingEvent { ActionEvent(name: "custom_field_action_saved", properties: nil) }
        static var regexAdded: some TrackingEvent { ActionEvent(name: "custom_field_regex_added", properties: nil) }
        static var regexEdited: some TrackingEvent { ActionEvent(name: "custom_field_regex_edited", properties: nil) }
        static var regexDeleted: some TrackingEvent { ActionEvent(name: "custom_field_regex_deleted", properties: nil) }
    }
}
