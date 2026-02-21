final class AttachmentsExternalContent: ExternalContent {
    private let attachments: [AttachmentContent]

    init(_ attachments: [AttachmentContent]) {
        self.attachments = attachments
    }

    func hasContentConforming<T>(to request: T) -> Bool where T: ExternalContentRequest {
        request is FilesRequest
    }

    func load<T>(_ request: T) async throws(JournalError) -> T.Response where T: ExternalContentRequest {
        if request is FilesRequest {
            return try request.makeResponse(from: [.attachments(attachments)])
        } else {
            return try request.makeResponse(from: [])
        }
    }
}
