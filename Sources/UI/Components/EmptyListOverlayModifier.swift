import SwiftUI

struct EmptyListOverlayContent {
    let title: LocalizedStringKey
    let description: LocalizedStringKey
    let systemImage: String
}

extension EnvironmentValues {
    @Entry
    var emptyListOverlayContent: EmptyListOverlayContent?
}

struct EmptyListOverlayModifier: ViewModifier {
    @Environment(\.emptyListOverlayContent) private var listViewEmptyState
    var isEmpty: Bool

    func body(content: Content) -> some View {
        content
            .overlay {
                if let listViewEmptyState, isEmpty {
                    ContentUnavailableView(
                        listViewEmptyState.title,
                        systemImage: listViewEmptyState.systemImage,
                        description: Text(listViewEmptyState.description)
                    )
                }
            }
    }
}
