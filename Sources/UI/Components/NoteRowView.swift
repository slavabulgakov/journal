import SwiftUI

struct NoteRowView: View {
    var title: String
    var subtitle: AttributedString
    var folder: String?

    init(title: String, subtitle: String, folder: String?) {
        self.title = title
        let font = UIFont.preferredFont(forTextStyle: .subheadline)
        self.subtitle = AttributedString(subtitle, attributes: AttributeContainer([.foregroundColor: UIColor.secondaryLabel, .font: font]))
        self.folder = folder
    }

    init(title: String, subtitle: AttributedString, folder: String?) {
        self.title = title
        self.subtitle = subtitle
        self.folder = folder
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text(title).foregroundStyle(Color(.label)).font(.headline)
            Text(subtitle)
            if let folder {
                HStack(spacing: 0) {
                    Image(systemName: "folder")
                    Text(folder)
                }
                .foregroundStyle(Color(.secondaryLabel))
                .font(.subheadline)
            }
        }
        .lineLimit(1)
    }
}

#if DEBUG
#Preview {
    NoteRowView(title: "Test title", subtitle: "Test subtitle", folder: "Test folder title")
}
#endif
