#if DEBUG
import SwiftUI

struct DebugDuplicationListItemView: ListItemView {
    private static var colors = [String: Color]()
    private static let allColors: [Color] = [
        .black, .blue, .brown, .cyan, .gray, .green, .indigo, .mint, .orange, .pink, .purple, .red, .teal, .yellow
    ]
    private let title: AttributedString

    init(_ item: Folder) {
        var title = AttributedString("\(item.notes.count) | \(item.title): ")
        for note in item.notes.map(\.title).sorted() {
            var attributedText = AttributedString(note)
            var color = Self.colors[note]
            if color == nil {
                let index = abs(note.hash % Self.allColors.count)
                let selectedColor = Self.allColors[index]
                Self.colors[note] = selectedColor
                color = selectedColor
            }
            attributedText.foregroundColor = color
            title.append(attributedText)
            title.append(AttributedString(", "))
        }
        self.title = title
    }

    var body: some View {
        Text(title)
    }
}
#endif
