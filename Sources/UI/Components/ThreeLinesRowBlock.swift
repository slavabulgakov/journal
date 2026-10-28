import SwiftUI

struct ThreeLinesRowBlock: View {
    var title: String
    var subtitle: Text
    var detail: String
    var subtitleColor: Color = .secondary

    init(title: String, subtitle: LocalizedStringResource, detail: String, subtitleColor: Color = .secondary) {
        self.title = title
        self.subtitle = Text(subtitle)
        self.detail = detail
        self.subtitleColor = subtitleColor
    }

    init (title: String, verbatimSubtitle: String, detail: String, subtitleColor: Color = .secondary) {
        self.title = title
        subtitle = Text(verbatim: verbatimSubtitle)
        self.detail = detail
        self.subtitleColor = subtitleColor
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .foregroundStyle(Color(.label))
                .font(.headline)
            subtitle
                .foregroundStyle(subtitleColor)
                .font(.subheadline)
                .lineLimit(1)
            Text(detail)
                .foregroundStyle(Color(.secondaryLabel))
                .font(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
