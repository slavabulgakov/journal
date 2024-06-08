import SwiftUI

final class MainListItem: ObservableObject, Identifiable {
    @Published var title: String
    var id: UUID

    init(id: UUID, title: String) {
        self.id = id
        self.title = title
    }
}
