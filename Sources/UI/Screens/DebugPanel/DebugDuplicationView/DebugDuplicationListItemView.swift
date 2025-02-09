#if DEBUG
import SwiftUI

struct DebugDuplicationListItemView: ListItemView {
    static var colors = [String: Color]()
    private static let allColors: [Color] = [
        .black,
        .blue,
        .brown,
        .cyan,
        .gray,
        .green,
        .indigo,
        .mint,
        .orange,
        .pink,
        .purple,
        .red,
        .teal,
        .yellow
    ]
    var title: AttributedString

    init(_ item: ActionLink) {
        var title = AttributedString("\(item.schemes.count) | \(item.title): ")
        for scheme in item.schemes.map(\.name).sorted() {
            var attributedText = AttributedString(scheme)
            var color = Self.colors[scheme]
            if color == nil {
                let index = abs(scheme.hash % Self.allColors.count)
                let selectedColor = Self.allColors[index]
                Self.colors[scheme] = selectedColor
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
