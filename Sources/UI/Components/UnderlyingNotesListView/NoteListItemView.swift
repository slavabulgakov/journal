import SwiftUI

struct NoteListItemView: ListItemView {
    let title: String

    init(_ note: Note) {
        title = note.title
    }

    var body: some View {
        Text(title)
    }
}
