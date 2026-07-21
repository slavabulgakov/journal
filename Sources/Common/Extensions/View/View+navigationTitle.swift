import SwiftUI

extension View {
    @ViewBuilder
    func navigationTitle(_ title: String, isSyncing: Bool, count: Int?) -> some View {
        modifier(NavigationTitleSyncCountState(title: title, isSyncing: isSyncing, count: count))
    }

    @ViewBuilder
    func navigationTitle(_ title: String, isSyncing: Bool) -> some View {
        modifier(NavigationTitleAndSyncState(title: title, isSyncing: isSyncing))
    }
}

private struct NavigationTitleSyncCountState: ViewModifier {
    var title: String
    var isSyncing: Bool
    var count: Int?
    var stateString: String {
        isSyncing ? " (Syncing...)" : ""
    }

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .navigationTitle(title)
                .navigationSubtitle("\(count, default: "—") items\(stateString)")
        } else {
            content.navigationTitle(title)
        }
    }
}

private struct NavigationTitleAndSyncState: ViewModifier {
    var title: String
    var isSyncing: Bool

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .navigationTitle(title)
                .navigationSubtitle(isSyncing ? "Syncing..." : "Synced")
        } else {
            content.navigationTitle(title)
        }
    }
}
