import UniformTypeIdentifiers

struct FilesRequest: ExternalContentRequest {
    let types: [UTType] = [.image, .movie, .fileURL, .data]
    let excludedTypes = [UTType]()

    func makeResponse(from items: [ExternalContentItem]) -> [AttachmentContent] {
        var files = [AttachmentContent]()
        for item in items {
            switch item {
            case .image(let image, let fileName):
                files.append(.image(image: image, fileName: fileName))
            case .data(let data, let fileName):
                files.append(.data(data, fileName: fileName))
            case .fileURL(let url):
                files.append(.fileURL(url))
            default:
                continue
            }
        }
        return files
    }
}
