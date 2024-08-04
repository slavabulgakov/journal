import UIKit

struct FilesRequest: ExternalContentRequest {
    let types: [ExternalContentType] = [.image, .movie, .fileURL]
    let excludedTypes = [ExternalContentType]()

    func makeResponse(from items: [ExternalContentItem]) -> ([URL], [UIImage]) {
        (items.compactMap(\.fileURL), items.compactMap(\.image))
    }
}
