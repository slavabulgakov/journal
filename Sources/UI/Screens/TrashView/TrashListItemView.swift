import SwiftUI

struct TrashListItemView: ListItemView {
    let title: String
    let subtitle: String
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
            folder: "\(folder, default: String(localized: "Notes"))"
        )
    }
}
