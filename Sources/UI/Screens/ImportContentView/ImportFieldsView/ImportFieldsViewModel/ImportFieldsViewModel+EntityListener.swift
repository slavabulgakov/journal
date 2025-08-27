import Foundation

extension ImportFieldsViewModel: EntityListener {
    var entity: Note? { pickedNote?.note }

    func updated(_ entity: Note) {}

    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
