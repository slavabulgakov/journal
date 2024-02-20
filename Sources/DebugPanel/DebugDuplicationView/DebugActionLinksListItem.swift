import SwiftUI

final class DebugActionLinksListItem: ObservableObject, Identifiable {
    let title: AttributedString

    init(title: AttributedString) {
        self.title = title
    }
}
