import UniformTypeIdentifiers

protocol ExternalContentRequest {
    associatedtype Response
    var types: [UTType] { get }
    var excludedTypes: [UTType] { get }
    func makeResponse(from items: [ExternalContentItem]) throws(JournalError) -> Response
}
