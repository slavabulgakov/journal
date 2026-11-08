import SwiftUI

struct EmptyListOverlayContent {
    let title: LocalizedStringKey
    var description: LocalizedStringKey?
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
                    if let description = listViewEmptyState.description {
                        ContentUnavailableView(
                            listViewEmptyState.title,
                            systemImage: listViewEmptyState.systemImage,
                            description: Text(description)
                        )
                    } else {
                        ContentUnavailableView(
                            listViewEmptyState.title,
                            systemImage: listViewEmptyState.systemImage,
                        )
                    }
                }
            }
    }
}
