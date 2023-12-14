import SwiftUI

class DebugCustomFieldsListItem: ObservableObject, Identifiable {
    let title: AttributedString

    init(title: AttributedString) {
        self.title = title
    }
}
