import SwiftUI

extension View {
    @ViewBuilder
    func navigationTitle(verbatim title: String, isSyncing: Bool, count: Int?) -> some View {
        modifier(NavigationTitleSyncCountState(title: Text(verbatim: title), isSyncing: isSyncing, count: count))
    }

    @ViewBuilder
    func navigationTitle(_ title: LocalizedStringKey, isSyncing: Bool, count: Int?) -> some View {
        modifier(NavigationTitleSyncCountState(title: Text(title), isSyncing: isSyncing, count: count))
    }

    @ViewBuilder
    func navigationTitle(_ titleKey: LocalizedStringKey, isSyncing: Bool) -> some View {
        modifier(NavigationTitleAndSyncState(title: Text(titleKey), isSyncing: isSyncing))
    }
}

private struct NavigationTitleSyncCountState: ViewModifier {
    var title: Text
    var isSyncing: Bool
    var count: Int?
    private var subtitle: LocalizedStringKey {
        switch (count, isSyncing) {
        case let (count?, false): "\(count) items"
        case let (count?, true):  "\(count) items (Syncing...)"
        case (nil, false): "— items"
        case (nil, true): "— items (Syncing...)"
        }
    }

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .navigationTitle(title)
                .navigationSubtitle(subtitle)
        } else {
            content.navigationTitle(title)
        }
    }
}

private struct NavigationTitleAndSyncState: ViewModifier {
    var title: Text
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
