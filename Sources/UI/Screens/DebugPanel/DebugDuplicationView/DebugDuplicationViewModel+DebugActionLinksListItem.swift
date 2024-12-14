#if DEBUG
import SwiftUI

extension DebugDuplicationViewModel {
    final class DebugActionLinksListItem: ObservableObject, Identifiable {
        let title: AttributedString

        init(title: AttributedString) {
            self.title = title
        }
    }
}
#endif
