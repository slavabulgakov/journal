import Foundation

enum JournalError: Error, LocalizedError, CustomStringConvertible {
    case unexpected(localizedDescription: String? = nil, path: String = #file, line: Int = #line, function: String = #function)

    var errorDescription: String? {
        switch self {
        case .unexpected(let localizedDescription, _, _, _):
            return localizedDescription ?? "Unexpected error happened. We are solving the issue"
        }
    }

    var description: String {
        switch self {
        case .unexpected(_, let path, let line, let function):
            let file = path.split(separator: "/").map(String.init).last ?? path
            return "JournalError.unexpected in \(function)@\(file):\(line)"
        }
    }
}
