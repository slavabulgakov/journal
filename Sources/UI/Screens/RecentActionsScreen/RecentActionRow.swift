import SwiftUI

struct RecentActionRow: View {
    let item: RecentActionsListItem
    let onTap: () -> Void
    let onInfoTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onTap) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.actionTitle)
                        .foregroundStyle(Color(.label))
                        .font(.headline)
                    Text(item.noteTitle)
                        .foregroundStyle(Color(.secondaryLabel))
                        .font(.subheadline)
                        .lineLimit(1)
                    Text(item.date)
                        .foregroundStyle(Color(.secondaryLabel))
                        .font(.caption)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: onInfoTap) {
                Image(systemName: "info.circle")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
    }
}
