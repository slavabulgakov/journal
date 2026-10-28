import SwiftUI

struct RecentActionRow: View {
    let item: RecentActionsListItem
    let onTap: () -> Void
    let onInfoTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onTap) {
                ThreeLinesRowBlock(
                    title: item.actionTitle,
                    verbatimSubtitle: item.noteTitle,
                    detail: item.date,
                    subtitleColor: .primary
                )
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
