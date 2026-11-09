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
    @Environment(\.emptyListOverlayContent) private var emptyListOverlayContent
    var isEmpty: Bool

    func body(content: Content) -> some View {
        content
            .overlay {
                if let emptyListOverlayContent, isEmpty {
                    if let description = emptyListOverlayContent.description {
                        ContentUnavailableView(
                            emptyListOverlayContent.title,
                            systemImage: emptyListOverlayContent.systemImage,
                            description: Text(description)
                        )
                    } else {
                        ContentUnavailableView(
                            emptyListOverlayContent.title,
                            systemImage: emptyListOverlayContent.systemImage
                        )
                    }
                }
            }
    }
}
