import SwiftUI

struct ListItemView<T: ListItem>: View {
    private let item: T

    init(item: T) {
        self.item = item
    }

    var body: some View {
        Group {
            if let systemImage = item.systemImage {
                Button(action: { item.tap() }, label: { Label(item.title, systemImage: systemImage)})
            } else {
                Button(item.title, action: { item.tap() })
            }
        }.swipeActions(content: { swipeActions(item: item) })
    }

    @ViewBuilder
    private func swipeActions(item: T) -> some View {
        if let delete = item.delete {
            Button(role: .destructive, action: {
                delete()
            }, label: { Label("delete", systemImage: "trash") })
        }
        if let edit = item.edit {
            Button(action: {
                edit()
            }, label: { Label("edit", systemImage: "pencil") }).tint(.orange)
        }
    }
}
