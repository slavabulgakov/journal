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

    // MARK: - Recent actions
    case recentActionExecuted
    case recentActionsDeleted(count: Int)
    case recentActionNoteOpened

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

    var name: String {
        switch self {
        case .screenOpened: return "screen_opened"
        case .noteCreated: return "note_created"
        case .noteSaved: return "note_saved"
        case .noteEditingStarted: return "note_editing_started"
        case .noteCreationCancelled: return "note_creation_cancelled"
        case .noteEditingCancelled: return "note_editing_cancelled"
        case .noteFieldAdded: return "note_field_added"
        case .noteMoved: return "note_moved"
        case .folderCreated: return "folder_created"
        case .folderUpdated: return "folder_updated"
        case .folderTemplateSet: return "folder_template_set"
        case .folderTemplateRemoved: return "folder_template_removed"
        case .customFieldDefinitionCreated: return "custom_field_definition_created"
        case .customFieldDefinitionUpdated: return "custom_field_definition_updated"
        case .customFieldDefinitionDeleted: return "custom_field_definition_deleted"
        case .customFieldDefinitionExported: return "custom_field_definition_exported"
        case .customFieldActionSaved: return "custom_field_action_saved"
        case .customFieldRegexAdded: return "custom_field_regex_added"
        case .customFieldRegexEdited: return "custom_field_regex_edited"
        case .customFieldRegexDeleted: return "custom_field_regex_deleted"
        case .noteRecoveredFromTrash: return "note_recovered_from_trash"
        case .notePermanentlyDeleted: return "note_permanently_deleted"
        case .recentActionExecuted: return "recent_action_executed"
        case .recentActionsDeleted: return "recent_actions_deleted"
        case .recentActionNoteOpened: return "recent_action_note_opened"
        case .importFromTextStarted: return "import_from_text_started"
        case .importFromPasteboardStarted: return "import_from_pasteboard_started"
        case .importFromCameraStarted: return "import_from_camera_started"
        case .importFromFilesStarted: return "import_from_files_started"
        case .importSaved: return "import_saved"
        case .importCancelled: return "import_cancelled"
        case .feedbackSent: return "feedback_sent"
        }
    }

    var properties: [String: Any]? {
        switch self {
        case .screenOpened(let screen):
            return ["screen": screen.rawValue]
        case .recentActionsDeleted(let count):
            return ["count": count]
        default:
            return nil
        }
    }
}
