import SwiftUI

struct ThreeLinesRowBlock: View {
    var title: String
    var subtitle: String
    var detail: String
    var subtitleColor: Color = .secondary

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .foregroundStyle(Color(.label))
                .font(.headline)
            Text(subtitle)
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
