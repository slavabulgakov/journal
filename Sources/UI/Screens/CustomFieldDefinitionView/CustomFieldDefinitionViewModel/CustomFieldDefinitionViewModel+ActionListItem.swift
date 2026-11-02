import Foundation

extension CustomFieldDefinitionViewModel {
    struct ActionListItem: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let tap: () -> Void
        let delete: () -> Void
    }
}
