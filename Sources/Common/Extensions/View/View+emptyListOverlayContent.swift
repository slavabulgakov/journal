import SwiftUI

extension View {
    func emptyListOverlayContent(
        title: LocalizedStringKey,
        description: LocalizedStringKey? = nil,
        systemImage: String
    ) -> some View {
        environment(
            \.emptyListOverlayContent,
             EmptyListOverlayContent(
                title: title,
                description: description,
                systemImage: "list.bullet"
             )
        )
    }
}
