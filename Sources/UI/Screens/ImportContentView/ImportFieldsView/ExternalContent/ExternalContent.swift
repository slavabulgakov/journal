import UIKit

@MainActor
protocol ExternalContent {
    func hasContentConforming<T: ExternalContentRequest>(to request: T) -> Bool
    func load<T: ExternalContentRequest>(_ request: T) async throws(JournalError) -> T.Response
}
