#if DEBUG
import SwiftUI

struct DebugDuplicationListItemView: ListItemView {
    private static var colors = [String: Color]()
    private static let allColors: [Color] = [
        .black, .blue, .brown, .cyan, .gray, .green, .indigo, .mint, .orange, .pink, .purple, .red, .teal, .yellow
    ]
    private let title: AttributedString

    init(_ folder: Folder) {
        let notes = folder.notes.filter({ $0.deduplicated == nil })
        var title = AttributedString("\(notes.count) | \(folder.title): ")
        for note in notes.map(\.title).sorted() {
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
