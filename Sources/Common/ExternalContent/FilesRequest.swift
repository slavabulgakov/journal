struct FilesRequest: ExternalContentRequest {
    let types: [ExternalContentType] = [.image, .movie, .fileURL]
    let excludedTypes = [ExternalContentType]()

    func makeResponse(from items: [ExternalContentItem]) throws(JournalError) -> AttachmentContent {
        for item in items {
            switch item {
            case .image(let image, let fileName):
                return .image(image: image, fileName: fileName)
            case .data(let data, let fileName):
                return .data(data, fileName: fileName)
            case .fileURL(let url):
                return .fileURL(url)
            default:
                continue
            }
        }
        throw JournalError.unexpected()
    }
}
