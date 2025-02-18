struct TextRequest: ExternalContentRequest {
    let types: [ExternalContentType] = [.text, .url]
    let excludedTypes: [ExternalContentType] = [.fileURL]

    func makeResponse(from items: [ExternalContentItem]) throws(JournalError) -> String {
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
