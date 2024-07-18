import Foundation

struct ActionLinkModel: Model {
    let id: UUID
    let title: String
    let regexes: [String]
    let transformationsRaw: [String: [String: String]]

    init(entity: ActionLink) {
        id = entity.id
        title = entity.name
        regexes = entity.regexes
        transformationsRaw
    }
}
