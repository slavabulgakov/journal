struct TextRequest: ExternalContentRequest {
    let types: [ExternalContentType] = [.text, .url]
    let excludedTypes: [ExternalContentType] = [.fileURL]

    func makeResponse(from items: [ExternalContentItem]) -> String {
        items.compactMap(\.text).joined(separator: "\n")
    }
}
