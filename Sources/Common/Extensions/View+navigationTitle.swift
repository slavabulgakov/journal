import SwiftUI

extension View {
    @ViewBuilder
    func navigationTitle(_ string: String, isSyncing: Bool) -> some View {
        modifier(NavigationTitleAndSyncState(string: string, isSyncing: isSyncing))
    }
}

private struct NavigationTitleAndSyncState: ViewModifier {
    var string: String
    var isSyncing: Bool
    var stateString: String? {
        isSyncing ? "Syncing..." : nil
    }

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .navigationTitle(string)
                .navigationSubtitle(stateString ?? "Synced")
        } else {
            content.navigationTitle(stateString ?? string)
        }
    }
}
