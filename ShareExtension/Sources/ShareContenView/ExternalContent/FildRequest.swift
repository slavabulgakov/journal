import Foundation

struct FildRequest: ExternalContentRequest {
    let types: [ExternalContentType] = [.fild]
    let excludedTypes = [ExternalContentType]()

    func makeResponse(from items: [ExternalContentItem]) throws(JournalError) -> TransferContainer {
        let optionalURL = items.first?.url
        let url = try optionalURL.unwrap()
        do {
            let data = try Data(contentsOf: url)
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
    var url: URL? {
        switch self {
        case .fileURL(let url):
            return url
        case .data, .image, .text:
            return nil
        }
    }
}
