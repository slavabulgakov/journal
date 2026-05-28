import Foundation
import UniformTypeIdentifiers

struct FildRequest: ExternalContentRequest {
    let types: [UTType] = [.fild]
    let excludedTypes = [UTType]()

    func makeResponse(from items: [ExternalContentItem]) throws(JournalError) -> TransferContainer {
        let optionalData = try items.first?.data
        let data = try optionalData.unwrap()
        let link = try JournalError.wrap(JSONDecoder().decode(TransferContainer.self, from: data), localizedDescription: "The app doesn't currently support this data type. We are working to support it.")
        return link
    }
}

private extension ExternalContentItem {
    var data: Data? {
        get throws(JournalError) {
            switch self {
            case .fileURL(let url):
                try url.secure.access { url throws(JournalError) in
                    try JournalError.wrap(Data(contentsOf: url))
                }
            case .fild(let data, _):
                data
            case .image, .text, .attachments:
                nil
            }
        }
    }
}
