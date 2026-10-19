import SwiftUI

struct NotesListItemView: ListItemView {
    @Environment(\.isAllNotesFolder) var isAllNotesFolder
    var title: String
    var subtitle: String
    var folder: String?

    init(_ note: Note) {
        title = note.title
        subtitle = note.subtitle
        folder = note.folder?.title
    }

    var body: some View {
        NoteRowView(
            title: title,
            subtitle: subtitle,
            folder: isAllNotesFolder ? "\(folder, default: String(localized: "Notes"))" : nil
        )
    }
}

extension EnvironmentValues {
    @Entry
    var isAllNotesFolder: Bool = false
}
