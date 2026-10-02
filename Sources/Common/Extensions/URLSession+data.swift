import Foundation

extension URLSession {
    static func data(from url: URL) async throws -> Data {
        let data: Data
        let response: URLResponse
        let session: URLSession
        #if DEBUG
        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        session = URLSession(configuration: configuration)
        #else
        session = .shared
        #endif
        do {
            (data, response) = try await session.data(from: url)
        } catch let e as URLError where e.code == .notConnectedToInternet {
            throw JournalError.expected(localizedDescription: "Could not connect to the server. Please check your internet connection and try again.")
        }
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw JournalError.unexpected(reason: "Wrong response status code: \(http.statusCode). URL: \(url)")
        }
        return data
    }
}
