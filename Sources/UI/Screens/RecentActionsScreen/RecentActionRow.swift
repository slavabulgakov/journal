import SwiftUI

struct RecentActionRow: View {
    let action: ActionEntry
    let onTap: () -> Void
    let onInfoTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onTap) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(action.title)
                        .foregroundStyle(Color(.label))
                        .font(.headline)
                    Text(action.noteTitle)
                        .foregroundStyle(Color(.secondaryLabel))
                        .font(.subheadline)
                    Text(action.created.formatted(.dateTime))
                        .foregroundStyle(Color(.secondaryLabel))
                        .font(.caption)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            Button(action: onInfoTap) {
                Image(systemName: "info.circle")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
    }
}
