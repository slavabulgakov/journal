import Foundation

extension ShareContenViewModel: EntityListener {
    var entity: Note? { pickedNote?.note }

    func updated(_ entity: Note) {}

    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
