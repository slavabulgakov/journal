import SwiftUI

struct FolderListItemView: ListItemView {
    let title: String

    init(_ note: Folder) {
        title = note.title
    }

    var body: some View {
        Label(title, systemImage: "folder.badge.person.crop")
    }
}
