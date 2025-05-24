protocol ExternalContentRequest {
    associatedtype Response
    var types: [ExternalContentType] { get }
    func makeResponse(from items: [ExternalContentItem]) -> Response
}
