enum Screen: Hashable {
    case foldersList
    case actionLinks
    case actionLink(ActionLink)
    case trash
    case notesList(Folder)
    case allNotes
    case notesFolder
    case note(Note)
    case transformConfigView([String: ActionLink.VariableTransforms], ([String: ActionLink.VariableTransforms]) -> Void)
    #if DEBUG
    case debugPerfomanceView
    case debugDuplicationView
    #endif

    var rawValue: String {
        switch self {
        case .foldersList: return "folders"
        case .actionLinks: return "actionLinks"
        case .actionLink: return "actionLink"
        case .trash: return "trash"
        case .notesList: return "notesList"
        case .allNotes: return "allNotes"
        case .notesFolder: return "notesFolder"
        case .note: return "note"
        case .transformConfigView: return "transformConfigView"
#if DEBUG
        case .debugPerfomanceView: return "debugPerfomanceView"
        case .debugDuplicationView: return "debugDuplicationView"
#endif
        }
    }

    static func == (lhs: Screen, rhs: Screen) -> Bool {
        lhs.rawValue == rhs.rawValue
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue)
    }
}
