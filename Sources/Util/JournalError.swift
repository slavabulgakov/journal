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

struct SourceLocationError<T: Error>: Error, LocalizedError, CustomStringConvertible {
    let file: String
    let path: String
    let line: Int
    let function: String
    let error: T
    
    var errorDescription: String? {
        error.localizedDescription
    }
    
    var description: String {
        "\(type(of: self)) => `\(function)@\(file):\(line)`, reason: `\(error)`"
    }
    
    init(path: String = #file, line: Int = #line, function: String = #function, error: T) {
        file = path.split(separator: "/").map(String.init).last ?? path
        self.path = path
        self.line = line
        self.function = function
        self.error = error
    }
}

func annotateError<T>(_ execute: @autoclosure () throws -> T, path: String = #file, line: Int = #line, function: String = #function) throws -> T {
    do {
        return try execute()
    } catch {
        throw SourceLocationError(path: path, line: line, function: function, error: error)
    }
}
