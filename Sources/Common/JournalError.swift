import Foundation

enum JournalError: Error, LocalizedError, CustomStringConvertible {
    case unexpected(localizedDescription: String? = nil, path: String = #file, line: Int = #line, function: String = #function, originalError: Error? = nil)

    var errorDescription: String? {
        switch self {
        case .unexpected(let localizedDescription, _, _, _, _):
            return localizedDescription ?? "Unexpected error happened. We are solving the issue"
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
}
