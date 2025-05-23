struct TextRequest: ExternalContentRequest {
    let types: [ExternalContentType] = [.text, .url]

    func makeResponse(from items: [ExternalContentItem]) -> String {
        items.compactMap(\.text).joined(separator: "\n")
    }
}

private extension ExternalContentItem {
    var text: String? {
        if case .text(let text) = self {
            return text
        }
        return nil
    }
}
