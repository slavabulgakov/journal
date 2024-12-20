import SwiftUI

struct TrashListItemView: ListItemView {
    let title: String
    let subtitle: String?

    init(_ note: Note) {
        title = note.title
        subtitle = note.folder?.title
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
            if let subtitle {
                Label(subtitle, systemImage: "folder")
            }
        }
    }
}
