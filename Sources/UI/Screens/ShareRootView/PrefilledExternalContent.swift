final class PrefilledExternalContent: ExternalContent {
    private let externalContentItems: [ExternalContentType: ExternalContentItem]

    init(_ externalContentItems: [ExternalContentType: ExternalContentItem]) {
        self.externalContentItems = externalContentItems
    }

    func hasContentConforming<T>(to request: T) -> Bool where T: ExternalContentRequest {
        externalContentItems.keys.contains(where: request.types.contains)
    }

    func load<T>(_ request: T) async throws(JournalError) -> T.Response where T: ExternalContentRequest {
        var items = [ExternalContentItem]()
        for type in request.types {
            if let item = externalContentItems[type] {
                items.append(item)
            }
        }
        return try request.makeResponse(from: items)
    }
}
