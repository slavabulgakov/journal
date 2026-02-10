import UniformTypeIdentifiers

final class PrefilledExternalContent: ExternalContent {
    private let externalContentItems: [UTType: [ExternalContentItem]]

    init(_ externalContentItems: [UTType: [ExternalContentItem]]) {
        self.externalContentItems = externalContentItems
    }

    init(_ externalContentItems: [UTType: ExternalContentItem]) {
        self.externalContentItems = externalContentItems.mapValues({ [$0] })
    }

    func hasContentConforming<T>(to request: T) -> Bool where T: ExternalContentRequest {
        externalContentItems.keys.contains(where: request.types.contains)
    }

    func load<T>(_ request: T) async throws(JournalError) -> T.Response where T: ExternalContentRequest {
        var items = [ExternalContentItem]()
        for type in request.types {
            let requestedItems = externalContentItems[type] ?? []
            for item in requestedItems {
                items.append(item)
            }
        }
        return try request.makeResponse(from: items)
    }
}
