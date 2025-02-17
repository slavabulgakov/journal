import Foundation

enum JournalError: Error, LocalizedError, CustomStringConvertible {
    case unexpected(localizedDescription: String? = nil, reason: String? = nil, path: String = #file, line: Int = #line, function: String = #function, originalError: Error? = nil)

    var errorDescription: String? {
        switch self {
        case .unexpected(let localizedDescription, _, _, _, _, _):
            return localizedDescription ?? "An unexpected error occurred. We are working to resolve the issue."
        }
    }

    var description: String {
        switch self {
        case .unexpected(_, let reason, let path, let line, let function, let originalError):
            let file = path.split(separator: "/").map(String.init).last ?? path
            var text = "\(reason ?? "JournalError.unexpected") in `\(function)@\(file):\(line)`"
            if let originalError {
                text += ", original error: `\(originalError)`"
            }
            return text
        }
    }

    static func wrap<T>(_ execute: @autoclosure () throws -> T, localizedDescription: String? = nil, path: String = #file, line: Int = #line, function: String = #function) throws(JournalError) -> T {
        do {
            return try execute()
        } catch {
            throw Self.unexpected(localizedDescription: localizedDescription, path: path, line: line, function: function, originalError: error)
        }
    }
}
