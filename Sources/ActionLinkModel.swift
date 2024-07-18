import Foundation

struct ActionLinkModel: Model {
    let id: UUID
    let title: String

    init(entity: ActionLink) {
        id = entity.id
        title = entity.name
    }
}
