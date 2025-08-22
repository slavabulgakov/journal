import UniformTypeIdentifiers

struct TextRequest: ExternalContentRequest {
    let types: [UTType] = [.text, .url]
    let excludedTypes: [UTType] = [.fileURL]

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
