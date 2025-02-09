import Foundation

enum JournalError: Error, LocalizedError, CustomStringConvertible {
    case unexpected(localizedDescription: String? = nil, path: String = #file, line: Int = #line, function: String = #function, originalError: Error? = nil)

    var errorDescription: String? {
        switch self {
        case .unexpected(let localizedDescription, _, _, _, _):
            return localizedDescription ?? "An unexpected error occurred. We are working to resolve the issue."
        }
    }

    var description: String {
        switch self {
        case .unexpected(_, let path, let line, let function, let originalError):
            let file = path.split(separator: "/").map(String.init).last ?? path
            var text = "JournalError.unexpected in `\(function)@\(file):\(line)`"
            if let originalError {
                text += ", original error: `\(originalError)`"
            }
            return text
        }
    }

    static func logAsUnexpectedError<T>(_ execute: @autoclosure () throws -> T, path: String = #file, line: Int = #line, function: String = #function) throws -> T {
        do {
            return try execute()
        } catch {
            let error = Self.unexpected(path: path, line: line, function: function, originalError: error)
            log(error, path: path, line: line, function: function, type: .error)
            throw error
        }
    }
}
