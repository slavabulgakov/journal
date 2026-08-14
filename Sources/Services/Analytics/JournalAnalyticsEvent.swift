enum JournalAnalyticsEvent: TrackingEvent {
    // MARK: - Screens
    case screenOpened(Screen)

    // MARK: - Notes
    case noteCreated
    case noteSaved
    case noteEditingStarted
    case noteCreationCancelled
    case noteEditingCancelled
    case noteFieldAdded
    case noteMoved

    // MARK: - Folders
    case folderCreated
    case folderUpdated
    case folderTemplateSet
    case folderTemplateRemoved

    // MARK: - Custom field definitions
    case customFieldDefinitionCreated
    case customFieldDefinitionUpdated
    case customFieldDefinitionDeleted
    case customFieldDefinitionExported
    case customFieldActionSaved
    case customFieldRegexAdded
    case customFieldRegexEdited
    case customFieldRegexDeleted

    // MARK: - Trash
    case noteRecoveredFromTrash
    case notePermanentlyDeleted

    // MARK: - Settings / import
    case importFromTextStarted
    case importFromPasteboardStarted
    case importFromCameraStarted
    case importFromFilesStarted
    case importSaved
    case importCancelled

    // MARK: - Feedback
    case feedbackSent
}

extension JournalAnalyticsEvent {
    enum Screen: String {
        case notesList = "notes_list"
        case note = "note"
        case addNote = "add_note"
        case foldersList = "folders_list"
        case folderSettings = "folder_settings"
        case settings = "settings"
        case trash = "trash"
        case recentActions = "recent_actions"
        case customFieldDefinitionsList = "custom_field_definitions_list"
        case customFieldDefinition = "custom_field_definition"
        case customFieldDefinitionsGallery = "custom_field_definitions_gallery"
        case importContent = "import_content"
        case feedback = "feedback"
        case callerIDSettings = "caller_id_settings"
    }
}
