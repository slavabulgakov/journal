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
            throw JournalError.unexpected(originalError: error)
        }
    }
}

private extension ExternalContentItem {
    var data: Data? {
        get throws {
            switch self {
            case .fileURL(let url):
                return try Data(contentsOf: url)
            case .data(let data, _):
                return data
            case .image, .text:
                return nil
            }
        }
    }
}
