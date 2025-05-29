struct TransferActionLink: Codable {
    var title: String
    var schemes: [String: String]
    var regexes: [String]
    var transformations: [String: [String: String]]
    var keyboards: [String: Int8]

    init(_ actionLink: ActionLink) {
        title = actionLink.title
        schemes = actionLink.schemesRaw
        regexes = actionLink.regexes
        transformations = actionLink.transformationsRaw
        keyboards = actionLink.keyboardsRaw
    }
}
