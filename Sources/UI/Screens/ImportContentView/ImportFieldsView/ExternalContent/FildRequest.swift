import Foundation
import UniformTypeIdentifiers

struct FildRequest: ExternalContentRequest {
    let types: [UTType] = [.fild]
    let excludedTypes = [UTType]()

    func makeResponse(from items: [ExternalContentItem]) throws(JournalError) -> TransferContainer {
        do {
            let optionalData = try items.first?.data
            let data = try optionalData.unwrap()
            let link = try JSONDecoder().decode(TransferContainer.self, from: data)
            return link
        } catch let error as JournalError {
            throw error
        } catch {
            throw JournalError.unexpected(localizedDescription: "The app doesn't currently support this data type. We are working to support it.", originalError: error)
        }
    }
}

private extension ExternalContentItem {
    var data: Data? {
        get throws {
            switch self {
            case .fileURL(let url):
                try url.secure.access { url in
                    try Data(contentsOf: url)
                }
            case .data(let data, _):
                data
            case .image, .text:
                nil
            }
        }
    }
}
