protocol ExternalContentRequest {
    associatedtype Response
    var types: [ExternalContentType] { get }
    var excludedTypes: [ExternalContentType] { get }
    func makeResponse(from items: [ExternalContentItem]) throws(JournalError) -> Response
}
