final class EmptyExternalContent: ExternalContent {
    func hasContentConforming<T>(to request: T) -> Bool where T : ExternalContentRequest {
        false
    }

    func load<T>(_ request: T) async throws(JournalError) -> T.Response where T : ExternalContentRequest {
        try request.makeResponse(from: [])
    }
}
