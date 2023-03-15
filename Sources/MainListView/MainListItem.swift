import SwiftUI

final class MainListItem: ObservableObject, ListItem {
    @Published var title: String
    var id: Int

    init(id: Int, title: String) {
        self.id = id
        self.title = title
    }
}
