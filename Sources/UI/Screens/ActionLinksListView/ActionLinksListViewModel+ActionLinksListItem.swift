import CoreData
import SwiftUI

extension ActionLinksListViewModel {
    final class ActionLinksListItem: ListItem {
        let id: UUID
        let title: String
        let tap: () -> Void
        let delete: (() -> Void)?
        let edit: (() -> Void)? = nil

        init(id: UUID, title: String, tap: @escaping () -> Void, delete: @escaping () -> Void) {
            self.id = id
            self.title = title
            self.tap = tap
            self.delete = delete
        }
    }
}
